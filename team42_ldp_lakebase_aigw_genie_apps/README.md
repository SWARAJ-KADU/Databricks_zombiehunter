Required tables
1. system.access.table_lineage (who reads and writes what)
Column	What we use it for
event_date	The day of the event, for the 365-day window
entity_type	JOB, PIPELINE, DASHBOARD_V3, NOTEBOOK and so on, to classify the actor
entity_id	The actor's id (fallback if the detailed id is missing)
entity_metadata.job_info.job_id	The real job id
entity_metadata.dlt_pipeline_info.dlt_pipeline_id	The real pipeline id
created_by	The person, for ad hoc actors. Also lets us drop System-User housekeeping.
source_table_full_name	The table that was read
target_table_full_name	The table that was written
source_type	Used to find views (value VIEW) when deriving view dependencies
target_type	In the check list, not yet used in code
statement_id	Links the rows of one query, so we can connect a view to its base tables
direct_access	True means the table was named directly, false means reached through a view. The key to view dependencies.
2. system.lakeflow.jobs (job list, kept as history)
Column	What we use it for
workspace_id, job_id	Identify a job and group its history rows
name	The job name
change_time	Orders the history so we can keep the newest row
3. system.lakeflow.job_run_timeline (every run)
Column	What we use it for
job_id, run_id	One row per run after grouping
period_start_time, period_end_time	Run start, end and duration
result_state	SUCCEEDED, FAILED and so on, for failure counts
4. system.billing.usage (what was consumed)
Column	What we use it for
usage_date	The day, for 30 and 90 day windows
usage_quantity	The DBUs consumed
usage_unit	To keep only DBU rows
sku_name	To look up the price
usage_metadata.job_id	Ties a cost to a job
usage_metadata.dlt_pipeline_id	Ties a cost to a pipeline
5. system.billing.list_prices (price per unit)
Column	What we use it for
sku_name	The join key to usage
pricing.default	The price per DBU
price_start_time	To pick the newest price per SKU
currency_code	To keep USD only
6. system.information_schema.tables (every table and view)
Column	What we use it for
table_catalog, table_schema, table_name	Build the full name catalog.schema.table
table_type	MANAGED, EXTERNAL, VIEW, MATERIALIZED_VIEW and so on
table_owner	The person who owns the asset
created	The creation date (for the new-asset grace period)