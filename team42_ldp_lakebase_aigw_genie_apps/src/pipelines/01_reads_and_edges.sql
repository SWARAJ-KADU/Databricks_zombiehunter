-- Which assets each job writes
CREATE OR REFRESH MATERIALIZED VIEW job_outputs AS
SELECT DISTINCT actor_id AS job_id, target_asset AS asset_id
FROM lineage_events
WHERE actor_type = 'JOB' AND target_asset IS NOT NULL;

-- Who reads each asset. A job reading its own output is not a real consumer.
CREATE OR REFRESH MATERIALIZED VIEW reads_by_actor AS
SELECT l.source_asset AS asset_id,
       l.actor_type,
       l.actor_id,
       MAX(l.event_date) AS last_read,
       COUNT(*)          AS read_events
FROM lineage_events l
LEFT ANTI JOIN job_outputs o
  ON l.source_asset = o.asset_id AND l.actor_id = o.job_id
WHERE l.source_asset IS NOT NULL
  AND l.event_date >= date_sub(current_date(), 365)
GROUP BY l.source_asset, l.actor_type, l.actor_id;

-- "If from_node is live, then to_node is live"
CREATE OR REFRESH MATERIALIZED VIEW support_edges AS
-- a live table keeps its writer job alive
SELECT asset_id AS from_node, job_id AS to_node
FROM job_outputs
UNION ALL
-- a live job keeps the assets it reads alive (recent reads only)
SELECT actor_id AS from_node, asset_id AS to_node
FROM reads_by_actor
WHERE actor_type = 'JOB'
  AND last_read >= date_sub(current_date(), ${idle_days})
UNION ALL
-- a live view or materialized view keeps its sources alive
SELECT asset_id AS from_node, depends_on_asset AS to_node
FROM asset_dependencies;