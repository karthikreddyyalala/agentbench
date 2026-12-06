-- 01_schema.sql : creates all 7 tables 

DROP TABLE IF EXISTS tool_calls, runs, tasks, benchmarks, agents, models, users CASCADE;

-- "user" is a reserved word in PostgreSQL, so the table is called users
CREATE TABLE users (
    user_id     SERIAL PRIMARY KEY,
    username    VARCHAR(50)  NOT NULL UNIQUE,
    email       VARCHAR(100) NOT NULL UNIQUE,
    password    VARCHAR(255) NOT NULL          -- stores a bcrypt hash, never plain text
);

CREATE TABLE models (
    model_id    SERIAL PRIMARY KEY,
    name        VARCHAR(50) NOT NULL,
    provider    VARCHAR(50) NOT NULL,
    version     VARCHAR(30),
    UNIQUE (name, provider)
);

-- Owns (User -> Agent) and Uses (Agent -> Model) become foreign keys here
CREATE TABLE agents (
    agent_id    SERIAL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    description TEXT,
    created_at  TIMESTAMP NOT NULL DEFAULT NOW(),
    user_id     INT NOT NULL REFERENCES users(user_id)   ON DELETE CASCADE,
    model_id    INT NOT NULL REFERENCES models(model_id) ON DELETE RESTRICT
);

-- Creates (User -> Benchmark)
CREATE TABLE benchmarks (
    benchmark_id SERIAL PRIMARY KEY,
    name         VARCHAR(100) NOT NULL,
    description  TEXT,
    category     VARCHAR(50)  NOT NULL,
    created_at   TIMESTAMP NOT NULL DEFAULT NOW(),
    user_id      INT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE
);

-- Contains (Benchmark -> Task)
CREATE TABLE tasks (
    task_id         SERIAL PRIMARY KEY,
    prompt          TEXT NOT NULL,
    expected_output TEXT NOT NULL,
    difficulty      VARCHAR(10) NOT NULL CHECK (difficulty IN ('Easy', 'Medium', 'Hard')),
    benchmark_id    INT NOT NULL REFERENCES benchmarks(benchmark_id) ON DELETE CASCADE
);

-- Performs (Agent -> Run) and On (Task -> Run)
CREATE TABLE runs (
    run_id        SERIAL PRIMARY KEY,
    start_time    TIMESTAMP NOT NULL,
    end_time      TIMESTAMP,
    total_tokens  INT NOT NULL DEFAULT 0 CHECK (total_tokens >= 0),
    cost          NUMERIC(10,4) NOT NULL DEFAULT 0 CHECK (cost >= 0),
    status        VARCHAR(10) NOT NULL DEFAULT 'Running'
                  CHECK (status IN ('Running', 'Completed', 'Failed')),
    actual_output TEXT,
    score         NUMERIC(5,2) CHECK (score BETWEEN 0 AND 100),
    agent_id      INT NOT NULL REFERENCES agents(agent_id) ON DELETE CASCADE,
    task_id       INT NOT NULL REFERENCES tasks(task_id)   ON DELETE CASCADE,
    CHECK (end_time IS NULL OR end_time >= start_time)
);

-- Logs (Run -> ToolCall)
CREATE TABLE tool_calls (
    call_id     SERIAL PRIMARY KEY,
    tool_name   VARCHAR(50) NOT NULL,
    input       JSONB,
    output      JSONB,
    duration_ms INT NOT NULL DEFAULT 0 CHECK (duration_ms >= 0),
    called_at   TIMESTAMP NOT NULL,
    run_id      INT NOT NULL REFERENCES runs(run_id) ON DELETE CASCADE
);