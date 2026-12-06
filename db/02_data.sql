-- 02_data.sql : sample data 

-- 4 users (passwords are bcrypt hashes, not real passwords)
INSERT INTO users (username, email, password) VALUES
('alex_dev',     'alex.dev@example.com',     '$2b$10$Qe8kL1vZpY3mN6tR9wX2uO7aB4cD5eF6gH7iJ8kL9mN0oP1qR2sT3'),
('priya_ml',     'priya.ml@example.com',     '$2b$10$Zx9cV8bN7mA6sD5fG4hJ3kL2qW1eR0tY9uI8oP7aS6dF5gH4jK3l2'),
('jordan_ai',    'jordan.ai@example.com',    '$2b$10$Lk2jH3gF4dS5aP6oI7uY8tR9eW0qA1sD2fG3hJ4kL5zX6cV7bN8m9'),
('sam_research', 'sam.research@example.com', '$2b$10$Mn4bV5cX6zL7kJ8hG9fD0sA1pO2iU3yT4rE5wQ6aS7dF8gH9jK0l1');

-- 5 LLMs
INSERT INTO models (name, provider, version) VALUES
('GPT-4o',          'OpenAI',     '2024-08-06'),
('Claude Sonnet 4', 'Anthropic',  '20250514'),
('Llama 3.1 70B',   'Meta',       '3.1'),
('Gemini 1.5 Pro',  'Google',     '002'),
('Mistral Large',   'Mistral AI', '2411');

-- 6 agents 
INSERT INTO agents (name, description, created_at, user_id, model_id) VALUES
('MathSolver-GPT',     'Solves word problems step by step',          '2026-10-01 09:00', 1, 1),
('MathSolver-Claude',  'Same math prompt, running on Claude',        '2026-10-01 09:15', 1, 2),
('CodeHelper-Llama',   'Writes short Python functions',              '2026-10-02 14:00', 2, 3),
('CodeHelper-GPT',     'Same coding prompt, running on GPT-4o',      '2026-10-02 14:20', 2, 1),
('ResearchBot-Gemini', 'Answers questions using search and a calculator', '2026-10-03 11:00', 3, 4),
('SupportBot-Mistral', 'Answers customer support questions',         '2026-10-04 16:30', 4, 5);

-- 3 benchmarks
INSERT INTO benchmarks (name, description, category, created_at, user_id) VALUES
('Math Reasoning Basics', 'Grade school word problems',          'Math',     '2026-10-01 10:00', 1),
('Python Code Gen',       'Small Python functions with one answer', 'Coding',   '2026-10-02 15:00', 2),
('Tool Use Tasks',        'Questions that need search or math tools', 'Tool Use', '2026-10-03 12:00', 3);

-- 12 tasks (4 per benchmark)
INSERT INTO tasks (prompt, expected_output, difficulty, benchmark_id) VALUES
('A shirt costs $25 and is 20% off. What is the sale price?', '20',                 'Easy',   1),
('Tom has 3 boxes with 12 apples each. He eats 5. How many are left?', '31',        'Easy',   1),
('A train goes 180 km in 2.5 hours. What is its speed in km/h?', '72',              'Medium', 1),
('Find x if 3x + 7 = 2x + 19.', '12',                                               'Medium', 1),
('Write a Python function that reverses a string.', 'def rev(s): return s[::-1]',   'Easy',   2),
('Write a Python function that checks if a number is prime.', 'def is_prime(n): ...', 'Medium', 2),
('Write a Python function that returns the nth Fibonacci number.', 'def fib(n): ...', 'Medium', 2),
('Write a Python function that merges two sorted lists.', 'def merge(a, b): ...',   'Hard',   2),
('What is the population of Arizona times 2?', '14,862,000',                        'Medium', 3),
('Who won the 2022 FIFA World Cup?', 'Argentina',                                   'Easy',   3),
('What is 15% of the height of Mount Everest in meters?', '1327.33',                'Medium', 3),
('How many years between the first Moon landing and today (2026)?', '57',           'Hard',   3);

-- 24 runs
INSERT INTO runs (start_time, end_time, total_tokens, cost, status, actual_output, score, agent_id, task_id) VALUES
-- math benchmark: GPT vs Claude
('2026-10-05 10:00:00', '2026-10-05 10:00:04', 310, 0.0031, 'Completed', '20',    100, 1, 1),
('2026-10-05 10:01:00', '2026-10-05 10:01:05', 342, 0.0034, 'Completed', '31',    100, 1, 2),
('2026-10-05 10:02:00', '2026-10-05 10:02:06', 401, 0.0040, 'Completed', '72',    100, 1, 3),
('2026-10-05 10:03:00', '2026-10-05 10:03:07', 455, 0.0046, 'Completed', '11',      0, 1, 4),
('2026-10-05 11:00:00', '2026-10-05 11:00:03', 280, 0.0025, 'Completed', '20',    100, 2, 1),
('2026-10-05 11:01:00', '2026-10-05 11:01:04', 300, 0.0027, 'Completed', '31',    100, 2, 2),
('2026-10-05 11:02:00', '2026-10-05 11:02:05', 365, 0.0033, 'Completed', '72',    100, 2, 3),
('2026-10-05 11:03:00', '2026-10-05 11:03:05', 390, 0.0035, 'Completed', '12',    100, 2, 4),
-- coding benchmark: Llama vs GPT
('2026-10-06 14:00:00', '2026-10-06 14:00:06', 520, 0.0010, 'Completed', 'def rev(s): return s[::-1]', 100, 3, 5),
('2026-10-06 14:01:00', '2026-10-06 14:01:09', 780, 0.0016, 'Completed', 'def is_prime(n): ... (misses n=1)', 70, 3, 6),
('2026-10-06 14:02:00', '2026-10-06 14:02:08', 690, 0.0014, 'Completed', 'def fib(n): ...', 90, 3, 7),
('2026-10-06 14:03:00', '2026-10-06 14:03:30', 0,   0.0000, 'Failed',    NULL,       0, 3, 8),
('2026-10-06 15:00:00', '2026-10-06 15:00:05', 610, 0.0061, 'Completed', 'def rev(s): return s[::-1]', 100, 4, 5),
('2026-10-06 15:01:00', '2026-10-06 15:01:07', 840, 0.0084, 'Completed', 'def is_prime(n): ...', 100, 4, 6),
('2026-10-06 15:02:00', '2026-10-06 15:02:06', 720, 0.0072, 'Completed', 'def fib(n): ...', 100, 4, 7),
('2026-10-06 15:03:00', '2026-10-06 15:03:11', 1100, 0.0110, 'Completed', 'def merge(a, b): ...', 85, 4, 8),
-- tool use benchmark: Gemini vs MathSolver-GPT
('2026-10-07 09:00:00', '2026-10-07 09:00:12', 950, 0.0048, 'Completed', '14,862,000', 100, 5, 9),
('2026-10-07 09:01:00', '2026-10-07 09:01:06', 420, 0.0021, 'Completed', 'Argentina',  100, 5, 10),
('2026-10-07 09:02:00', '2026-10-07 09:02:10', 880, 0.0044, 'Completed', '1327.33',    100, 5, 11),
('2026-10-07 09:03:00', '2026-10-07 09:03:09', 760, 0.0038, 'Completed', '56',          60, 5, 12),
('2026-10-07 10:00:00', '2026-10-07 10:00:08', 600, 0.0060, 'Completed', '14,000,000',  40, 1, 9),
('2026-10-07 10:01:00', '2026-10-07 10:01:03', 250, 0.0025, 'Completed', 'Argentina',  100, 1, 10),
('2026-10-07 10:02:00', '2026-10-07 10:02:09', 700, 0.0070, 'Completed', '1327.35',     90, 1, 11),
('2026-10-07 10:03:00', NULL,                    0, 0.0000, 'Running',   NULL,        NULL, 1, 12);

-- 12 tool calls (inputs and outputs are JSON since every tool looks different)
INSERT INTO tool_calls (tool_name, input, output, duration_ms, called_at, run_id) VALUES
('calculator', '{"expr": "25 * 0.8"}',        '{"result": 20}',      12, '2026-10-05 10:00:02', 1),
('calculator', '{"expr": "3 * 12 - 5"}',      '{"result": 31}',      10, '2026-10-05 10:01:03', 2),
('calculator', '{"expr": "180 / 2.5"}',       '{"result": 72}',      11, '2026-10-05 10:02:03', 3),
('code_runner', '{"code": "print(rev(\"abc\"))"}', '{"stdout": "cba"}', 140, '2026-10-06 15:00:03', 13),
('code_runner', '{"code": "print(fib(10))"}',  '{"stdout": "55"}',   155, '2026-10-06 15:02:04', 15),
('web_search', '{"query": "Arizona population 2025"}', '{"top_result": "7,431,000"}', 820, '2026-10-07 09:00:03', 17),
('calculator', '{"expr": "7431000 * 2"}',     '{"result": 14862000}', 9, '2026-10-07 09:00:09', 17),
('web_search', '{"query": "2022 World Cup winner"}', '{"top_result": "Argentina"}', 640, '2026-10-07 09:01:02', 18),
('web_search', '{"query": "Mount Everest height meters"}', '{"top_result": "8848.86"}', 710, '2026-10-07 09:02:02', 19),
('calculator', '{"expr": "8848.86 * 0.15"}',  '{"result": 1327.329}', 10, '2026-10-07 09:02:07', 19),
('web_search', '{"query": "first moon landing year"}', '{"top_result": "1969"}', 690, '2026-10-07 09:03:02', 20),
('web_search', '{"query": "Mount Everest height meters"}', '{"top_result": "8849"}', 730, '2026-10-07 10:02:02', 23);