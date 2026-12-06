const express = require('express');
const { Pool } = require('pg');

const app = express();
app.set('view engine', 'ejs');
app.use(express.urlencoded({ extended: false }));
app.use(express.static('public'));

// Connection settings.
const pool = new Pool({
  host: process.env.PGHOST || 'localhost',
  port: process.env.PGPORT || 5432,
  database: process.env.PGDATABASE || 'agentbench',
  user: process.env.PGUSER || process.env.USER,
  password: process.env.PGPASSWORD,
});

// database errors 
function showError(res, err) {
  res.status(400).render('error', { message: err.message, detail: err.detail || '' });
}

// Home page: row counts and runs per status
app.get('/', async (req, res) => {
  try {
    const counts = await pool.query(`
      SELECT (SELECT COUNT(*) FROM users)      AS users,
             (SELECT COUNT(*) FROM models)     AS models,
             (SELECT COUNT(*) FROM agents)     AS agents,
             (SELECT COUNT(*) FROM benchmarks) AS benchmarks,
             (SELECT COUNT(*) FROM tasks)      AS tasks,
             (SELECT COUNT(*) FROM runs)       AS runs,
             (SELECT COUNT(*) FROM tool_calls) AS tool_calls`);
    const statuses = await pool.query(`
      SELECT status, COUNT(*) AS total
      FROM runs
      GROUP BY status
      ORDER BY status`);
    res.render('home', { counts: counts.rows[0], statuses: statuses.rows });
  } catch (err) { showError(res, err); }
});

// Leaderboard: average score and cost per agent on one benchmark
app.get('/leaderboard', async (req, res) => {
  try {
    const benchmarks = await pool.query('SELECT benchmark_id, name FROM benchmarks ORDER BY benchmark_id');
    const benchmarkId = req.query.benchmark_id || benchmarks.rows[0].benchmark_id;
    const result = await pool.query(`
      SELECT a.name AS agent,
             m.name AS model,
             COUNT(r.run_id)        AS runs,
             ROUND(AVG(r.score), 1) AS avg_score,
             SUM(r.total_tokens)    AS tokens,
             SUM(r.cost)            AS total_cost
      FROM runs r
      JOIN agents a ON a.agent_id = r.agent_id
      JOIN models m ON m.model_id = a.model_id
      JOIN tasks t  ON t.task_id  = r.task_id
      WHERE t.benchmark_id = $1
        AND r.status = 'Completed'
      GROUP BY a.name, m.name
      ORDER BY avg_score DESC, total_cost ASC`, [benchmarkId]);
    res.render('leaderboard', { benchmarks: benchmarks.rows, benchmarkId: Number(benchmarkId), rows: result.rows });
  } catch (err) { showError(res, err); }
});

// Runs list, can be filtered by status
app.get('/runs', async (req, res) => {
  try {
    const status = req.query.status || '';
    const result = await pool.query(`
      SELECT r.run_id, r.start_time, r.status, r.score, r.total_tokens, r.cost,
             a.name AS agent, t.prompt
      FROM runs r
      JOIN agents a ON a.agent_id = r.agent_id
      JOIN tasks t  ON t.task_id  = r.task_id
      WHERE ($1 = '' OR r.status = $1)
      ORDER BY r.run_id`, [status]);
    res.render('runs', { runs: result.rows, status });
  } catch (err) { showError(res, err); }
});

// Start a new run
app.get('/runs/new', async (req, res) => {
  try {
    const agents = await pool.query('SELECT agent_id, name FROM agents ORDER BY agent_id');
    const tasks = await pool.query(`
      SELECT t.task_id, t.prompt, b.name AS benchmark
      FROM tasks t JOIN benchmarks b ON b.benchmark_id = t.benchmark_id
      ORDER BY t.task_id`);
    res.render('run_new', { agents: agents.rows, tasks: tasks.rows });
  } catch (err) { showError(res, err); }
});

app.post('/runs', async (req, res) => {
  try {
    // status defaults to Running and score stays NULL
    const result = await pool.query(`
      INSERT INTO runs (start_time, agent_id, task_id)
      VALUES (NOW(), $1, $2)
      RETURNING run_id`, [req.body.agent_id, req.body.task_id]);
    res.redirect('/runs/' + result.rows[0].run_id);
  } catch (err) { showError(res, err); }
});

// Run detail page with its tool calls
app.get('/runs/:id', async (req, res) => {
  try {
    const run = await pool.query(`
      SELECT r.*, a.name AS agent, m.name AS model, t.prompt, t.expected_output
      FROM runs r
      JOIN agents a ON a.agent_id = r.agent_id
      JOIN models m ON m.model_id = a.model_id
      JOIN tasks t  ON t.task_id  = r.task_id
      WHERE r.run_id = $1`, [req.params.id]);
    if (run.rows.length === 0) return res.status(404).render('error', { message: 'Run not found', detail: '' });
    const tools = await pool.query(`
      SELECT r.run_id, tc.tool_name, tc.input, tc.output, tc.duration_ms, tc.called_at
      FROM runs r
      LEFT JOIN tool_calls tc ON tc.run_id = r.run_id
      WHERE r.run_id = $1
      ORDER BY tc.called_at`, [req.params.id]);
    // LEFT JOIN keeps runs that have no tool calls (tool_name comes back NULL)
    const toolCalls = tools.rows.filter(t => t.tool_name !== null);
    res.render('run_detail', { run: run.rows[0], toolCalls });
  } catch (err) { showError(res, err); }
});

// Finish a run. The update and the optional tool call are saved together
// in one transaction, so if one fails neither is saved.
app.post('/runs/:id/finish', async (req, res) => {
  const client = await pool.connect();
  try {
    const b = req.body;
    await client.query('BEGIN');
    await client.query(`
      UPDATE runs
      SET end_time      = CASE WHEN $3 = 'Running' THEN NULL ELSE NOW() END,
          total_tokens  = $1,
          cost          = $2,
          status        = $3,
          actual_output = $4,
          score         = $5
      WHERE run_id = $6`,
      [b.total_tokens, b.cost, b.status, b.actual_output || null, b.score === '' ? null : b.score, req.params.id]);
    if (b.tool_name) {
      await client.query(`
        INSERT INTO tool_calls (tool_name, input, output, duration_ms, called_at, run_id)
        VALUES ($1, $2, $3, $4, NOW(), $5)`,
        [b.tool_name, JSON.stringify({ input: b.tool_input }), JSON.stringify({ output: b.tool_output }),
         b.duration_ms || 0, req.params.id]);
    }
    await client.query('COMMIT');
    res.redirect('/runs/' + req.params.id);
  } catch (err) {
    await client.query('ROLLBACK');
    showError(res, err);
  } finally {
    client.release();
  }
});

// Delete a run. Its tool calls are removed by ON DELETE CASCADE.
app.post('/runs/:id/delete', async (req, res) => {
  try {
    await pool.query('DELETE FROM runs WHERE run_id = $1', [req.params.id]);
    res.redirect('/runs');
  } catch (err) { showError(res, err); }
});

// Agents page: list, add and delete agents
app.get('/agents', async (req, res) => {
  try {
    const agents = await pool.query(`
      SELECT a.agent_id, a.name, a.description, u.username, m.name AS model,
             COUNT(r.run_id) AS runs
      FROM agents a
      JOIN users u  ON u.user_id  = a.user_id
      JOIN models m ON m.model_id = a.model_id
      LEFT JOIN runs r ON r.agent_id = a.agent_id
      GROUP BY a.agent_id, a.name, a.description, u.username, m.name
      ORDER BY a.agent_id`);
    const users = await pool.query('SELECT user_id, username FROM users ORDER BY user_id');
    const models = await pool.query('SELECT model_id, name, provider FROM models ORDER BY model_id');
    res.render('agents', { agents: agents.rows, users: users.rows, models: models.rows });
  } catch (err) { showError(res, err); }
});

app.post('/agents', async (req, res) => {
  try {
    await pool.query(`
      INSERT INTO agents (name, description, user_id, model_id)
      VALUES ($1, $2, $3, $4)`,
      [req.body.name, req.body.description || null, req.body.user_id, req.body.model_id]);
    res.redirect('/agents');
  } catch (err) { showError(res, err); }
});

app.post('/agents/:id/delete', async (req, res) => {
  try {
    await pool.query('DELETE FROM agents WHERE agent_id = $1', [req.params.id]);
    res.redirect('/agents');
  } catch (err) { showError(res, err); }
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log('AgentBench running at http://localhost:' + PORT));