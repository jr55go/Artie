-- Relabel published ARTEX / pentest identifiers that already live in a database.
-- Historical migrations stay unchanged because their checksums are recorded.

-- 0029 still seeds the historical ARTEX username. If a later replay inserts
-- that row after this rename already created Artie, drop the unused duplicate.
DELETE FROM users
WHERE lower(username) = 'artex'
  AND EXISTS (SELECT 1 FROM users WHERE lower(username) = 'artie');

UPDATE users
SET username = 'Artie',
    display_name = CASE
        WHEN display_name IN ('ARTEX', 'Artie') THEN 'Artie'
        ELSE display_name
    END
WHERE lower(username) = 'artex';

UPDATE agents
SET key = 'tech_research',
    name = CASE WHEN name IN ('Penetration Testing', 'Tech Research') THEN 'Tech Research' ELSE name END
WHERE key = 'pentest'
  AND NOT EXISTS (SELECT 1 FROM agents WHERE key = 'tech_research');

UPDATE conversations SET agent_key = 'tech_research' WHERE agent_key = 'pentest';
UPDATE skill_usage SET agent_key = 'tech_research' WHERE agent_key = 'pentest';
UPDATE tool_usage SET agent_key = 'tech_research' WHERE agent_key = 'pentest';
UPDATE agent_triggers SET agent_key = 'tech_research' WHERE agent_key = 'pentest';

UPDATE tools
SET agents = (
    SELECT COALESCE(jsonb_agg(
        CASE WHEN value = '"pentest"'::jsonb THEN '"tech_research"'::jsonb ELSE value END
    ), '[]'::jsonb)
    FROM jsonb_array_elements(tools.agents) AS value
)
WHERE agents @> '["pentest"]'::jsonb;

UPDATE intercept_pending
SET audit = replace(audit::text, '"pentest_action"', '"tech_research_action"')::jsonb
WHERE audit IS NOT NULL
  AND audit::text LIKE '%"pentest_action"%';

DO $$
BEGIN
    IF to_regprocedure('artex_cleanup_unused_indexes(boolean)') IS NOT NULL
       AND to_regprocedure('artie_cleanup_unused_indexes(boolean)') IS NULL THEN
        ALTER FUNCTION artex_cleanup_unused_indexes(boolean) RENAME TO artie_cleanup_unused_indexes;
    END IF;
END $$;

UPDATE mcp_servers SET env = jsonb_build_object('__artie_enc', env->>'__artex_enc') WHERE env ? '__artex_enc';
UPDATE notification_channels SET config = jsonb_build_object('__artie_enc', config->>'__artex_enc') WHERE config ? '__artex_enc';
UPDATE chat_bridges SET config = jsonb_build_object('__artie_enc', config->>'__artex_enc') WHERE config ? '__artex_enc';
UPDATE tools SET exec = jsonb_build_object('__artie_enc', exec->>'__artex_enc') WHERE exec ? '__artex_enc';
UPDATE traffic_rewrite_rules SET matchers = jsonb_build_object('__artie_enc', matchers->>'__artex_enc') WHERE matchers ? '__artex_enc';
UPDATE traffic_rewrite_rules SET actions = jsonb_build_object('__artie_enc', actions->>'__artex_enc') WHERE actions ? '__artex_enc';
UPDATE traffic_tamper_hooks SET matchers = jsonb_build_object('__artie_enc', matchers->>'__artex_enc') WHERE matchers ? '__artex_enc';
UPDATE traffic_tamper_hook_versions SET matchers = jsonb_build_object('__artie_enc', matchers->>'__artex_enc') WHERE matchers ? '__artex_enc';
