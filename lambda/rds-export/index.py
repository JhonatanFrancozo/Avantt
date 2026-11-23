import csv
import io
import logging
import os
from datetime import datetime, timezone

import boto3
import certifi
import pymysql
from pymysql.cursors import DictCursor

logger = logging.getLogger()
logger.setLevel(logging.INFO)

s3 = boto3.client("s3")
secrets_manager = boto3.client("secretsmanager")

EXPORT_COLUMNS = [
    "project_id",
    "project_name",
    "project_status",
    "task_id",
    "task_title",
    "task_status",
    "task_estimated_hours",
    "task_due_date",
    "task_is_overdue",
]

EXPORT_QUERY = """
    SELECT
        p.id AS project_id,
        p.nome AS project_name,
        p.status AS project_status,
        t.id AS task_id,
        t.titulo AS task_title,
        st.nome AS task_status,
        t.horas_estimadas AS task_estimated_hours,
        t.data_fim AS task_due_date,
        CASE
            WHEN st.nome <> 'Concluída'
                AND t.data_fim IS NOT NULL
                AND t.data_fim < CURDATE()
            THEN 1
            ELSE 0
        END AS task_is_overdue
    FROM tarefa AS t
    INNER JOIN projeto AS p ON p.id = t.projeto_id
    INNER JOIN status_tarefa AS st ON st.id = t.status_id
    ORDER BY p.id, t.id
"""


def lambda_handler(event, context):
    secret_response = secrets_manager.get_secret_value(
        SecretId=os.environ["DB_PASSWORD_SECRET_ARN"]
    )
    db_password = secret_response["SecretString"]

    with pymysql.connect(
        host=os.environ["DB_HOST"],
        port=int(os.environ.get("DB_PORT", "3306")),
        user=os.environ["DB_USER"],
        password=db_password,
        database=os.environ["DB_NAME"],
        connect_timeout=10,
        read_timeout=300,
        write_timeout=30,
        cursorclass=DictCursor,
        ssl={"ca": certifi.where(), "check_hostname": True},
    ) as connection:
        with connection.cursor() as cursor:
            cursor.execute(EXPORT_QUERY)
            rows = cursor.fetchall()

    output = io.StringIO(newline="")
    writer = csv.DictWriter(output, fieldnames=EXPORT_COLUMNS, extrasaction="ignore")
    writer.writeheader()
    writer.writerows(rows)

    exported_at = datetime.now(timezone.utc)
    key = f"exports/tasks_{exported_at:%Y%m%dT%H%M%SZ}.csv"
    s3.put_object(
        Bucket=os.environ["BRONZE_BUCKET"],
        Key=key,
        Body=output.getvalue().encode("utf-8"),
        ContentType="text/csv; charset=utf-8",
    )

    logger.info("Exported %d task rows to s3://%s/%s", len(rows), os.environ["BRONZE_BUCKET"], key)
    return {"bucket": os.environ["BRONZE_BUCKET"], "key": key, "rows": len(rows)}
