# AgentBench
CSE 412 Database Management, Fall 2026, Group 42
Akshay Voora, Akshith Kumar Dharavath, Aradhya Dixit, Karthik Reddy Yalala
AgentBench is a web app for logging and comparing LLM agent runs. Developers start runs of their agents on benchmark tasks, save the results, and compare agents on a leaderboard by score and cost. It runs on the PostgreSQL database we built in Phase 2.


## Tech stack
- Database: PostgreSQL
- Backend: Node.js with Express
- Database driver: pg (node-postgres)
- Frontend: EJS with plain CSS


## Folder structure
```
db/01_schema.sql     creates the 7 tables
db/02_data.sql       sample data
server.js            all routes and SQL queries
views/               HTML pages (EJS)
public/style.css     styles
```


## Setup
You need Node.js (v18 or newer) and PostgreSQL.
1. Create the database and load it:
  ```
  createdb agentbench
  psql -d agentbench -f db/01_schema.sql
  psql -d agentbench -f db/02_data.sql
  ```
2. Install and start the app:
  ```
  npm install
  npm start
  ```
3. Open http://localhost:3000
By default the app connects to the database `agentbench` on localhost:5432 as your computer's user name with no password. If your setup is different, set these before `npm start`:
```
PGUSER=postgres PGPASSWORD=yourpassword npm start
```
To reset the data to the starting state, run `01_schema.sql` and `02_data.sql` again.


## Features
| Page | What it does | SQL |
|---|---|---|
| Home | Row counts for every table and runs per status | SELECT, GROUP BY |
| Leaderboard | Average score, tokens and cost per agent on a benchmark | SELECT with JOIN, GROUP BY |
| Runs | All runs, filter by status | SELECT with JOIN |
| Run detail | One run and every tool call it made | SELECT with LEFT JOIN |
| Start Run | Logs a new run (status Running) | INSERT |
| Finish run | Saves output, score, tokens, cost and an optional tool call in one transaction | UPDATE, INSERT, BEGIN/COMMIT |
| Delete run | Deletes a run, its tool calls go with it | DELETE (ON DELETE CASCADE) |
| Agents | List, add and delete agents | SELECT, INSERT, DELETE |

If a value breaks a database rule (for example a score above 100), the database rejects it and the app shows the error.


## Login
No login is needed. The app opens straight to the dashboard.

