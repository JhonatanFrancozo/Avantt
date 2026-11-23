-- Substitua <BUCKET_PREFIX> e <ACCOUNT_ID> pelos valores do stack Storage.
CREATE EXTERNAL TABLE tarefas.wide_table_tasks (
    project_id STRING,
    project STRING,
    project_status STRING,
    total_tarefas INT,
    total_horas_estimadas DOUBLE,
    tarefas_atrasadas INT,
    data_processamento STRING
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.OpenCSVSerde'
WITH SERDEPROPERTIES (
    'separatorChar' = ',',
    'quoteChar' = '"'
)
STORED AS TEXTFILE
LOCATION 's3://<BUCKET_PREFIX>-gold-<ACCOUNT_ID>/tasks_gold/'
TBLPROPERTIES ('skip.header.line.count'='1');
