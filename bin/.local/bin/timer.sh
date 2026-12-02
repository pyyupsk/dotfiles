#!/bin/sh
# timer.sh start "<title>" | stop | title "<title>"   (solidtime)
db() { docker exec -i solidtime-database-1 sh -c 'psql -U ${POSTGRES_USER:-solidtime} -d ${POSTGRES_DB:-solidtime} -t -A'; }
esc() { printf %s "$1" | sed "s/'/''/g"; }
stop_sql="update time_entries set \"end\"=date_trunc('second', now() at time zone 'UTC') where \"end\" is null returning description || ' ' || (\"end\"-start);"
case "$1" in
  start) [ -n "$2" ] || { echo "title required"; exit 1; }
    echo "$stop_sql
insert into time_entries (id, description, start, billable_rate, billable, user_id, organization_id, project_id, task_id, tags, created_at, updated_at, member_id, client_id, is_imported, type)
select gen_random_uuid(), '$(esc "$2")', date_trunc('second', now() at time zone 'UTC'), billable_rate, billable, user_id, organization_id, project_id, task_id, tags, now() at time zone 'UTC', now() at time zone 'UTC', member_id, client_id, false, type
from time_entries where id='befd8115-31f9-4813-8e67-13d2a66625ab' returning 'started ' || description;" | db ;;
  stop) echo "$stop_sql" | db ;;
  title) echo "update time_entries set description='$(esc "$2")' where \"end\" is null returning 'renamed ' || description;" | db ;;
  *) echo "usage: timer.sh start <title> | stop | title <title>" ;;
esac
