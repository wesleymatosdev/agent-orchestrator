-- Widen the sessions.harness CHECK to allow the ZCode adapter (Z.ai's
-- official coding agent, github.com/zai-org/ZCode). Sequential version,
-- matching the harness-migration convention (0192/0194/0202); SQLite cannot
-- ALTER a CHECK constraint, so this rewrites the sessions schema with the
-- drift-resistant anchor pattern: every shipped constraint variant ends with
-- the retained 'fake' fixture harness, so replacing "'fake'))" inserts
-- 'zcode' directly before it regardless of which earlier harness migrations
-- the database took (including the legacy QM-variant branch, which keeps its
-- 'qm' entry).
--
-- The LIKE guards cover every harness predecessor this migration can find in
-- the constraint when it runs (all harness migrations up to 0202: openhands
-- 0192, command-code 0194, memcode 0202, plus the long-standing names), so a
-- partially widened schema no-ops instead of silently writing a shape this
-- migration does not understand; the reconcileSchema repair also knows
-- 'zcode'. Harness migrations with timestamp versions ship later than this
-- sequential version, so their harnesses (hermes, stakpak, docker-agent,
-- minimax-code, open-interpreter, tau, mastra-code) are deliberately not
-- guarded here: they are never present when this runs.
--
-- usage_bindings carries its own narrower harness CHECK (harnesses whose
-- usage AO can bind to a provider account). Prior harness migrations left it
-- alone and this one does too.

-- +goose NO TRANSACTION
-- +goose Up
-- +goose StatementBegin
PRAGMA writable_schema = ON;
-- +goose StatementEnd
-- +goose StatementBegin
UPDATE sqlite_master
SET sql = replace(sql, '''fake''))', '''zcode'', ''fake''))')
WHERE type = 'table' AND name = 'sessions'
  AND sql LIKE '%CHECK (harness IN (%'
  AND sql LIKE '%''fx''%'
  AND sql LIKE '%''omp''%'
  AND sql LIKE '%''gemini''%'
  AND sql LIKE '%''unreal-agent''%'
  AND sql LIKE '%''codewhale''%'
  AND sql LIKE '%''mimo-code''%'
  AND sql LIKE '%''deepseek-harness''%'
  AND sql LIKE '%''opencode-v2''%'
  AND sql LIKE '%''openhands''%'
  AND sql LIKE '%''command-code''%'
  AND sql LIKE '%''memcode''%'
  AND sql NOT LIKE '%''zcode''%';
-- +goose StatementEnd
-- +goose StatementBegin
PRAGMA writable_schema = RESET;
-- +goose StatementEnd

-- +goose Down
-- +goose StatementBegin
PRAGMA writable_schema = ON;
-- +goose StatementEnd
-- +goose StatementBegin
UPDATE sqlite_master
SET sql = replace(sql, '''zcode'', ''fake''))', '''fake''))')
WHERE type = 'table' AND name = 'sessions';
-- +goose StatementEnd
-- +goose StatementBegin
PRAGMA writable_schema = RESET;
-- +goose StatementEnd
