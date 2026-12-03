'''
EXEMPLO

Requisição dos objetos

response = (s3.list_objects(Bucket=BUCKET_NAME))
arquivos = [obj ["Key"] for obj in response["Contents"]]
# print(arquivos)

Requisição da tabela clientes

file_key = 'clientes.parquet'
response = s3.get_object(Bucket=BUCKET_NAME, Key=file_key)
parquet_bytes = response["Body"].read()
df_clientes = pd.read_parquet(io.BytesIO(parquet_bytes))
# print(df_clientes)

Conectando Banco de Dados 

engine = create_engine(DATABASE_URL)

df_clientes.to_sql(
    "clientes",
    engine,
    if_exists="replace",
    index=False,
)
'''

import boto3
import io
import os
import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine

# Carrega as credenciais do arquivo .env (na mesma pasta deste script)
load_dotenv(os.path.join(os.path.dirname(os.path.abspath(__file__)), '.env'))

S3_ENDPOINT_URL = os.environ['S3_ENDPOINT_URL']
AWS_REGION = os.environ['AWS_REGION']
AWS_ACCESS_KEY_ID = os.environ['AWS_ACCESS_KEY_ID']
AWS_SECRET_ACCESS_KEY = os.environ['AWS_SECRET_ACCESS_KEY']
BUCKET_NAME = os.environ['BUCKET_NAME']
DATABASE_URL = os.environ['DATABASE_URL']

s3 = boto3.client(
    "s3",
    region_name=AWS_REGION,
    endpoint_url=S3_ENDPOINT_URL,
    aws_access_key_id=AWS_ACCESS_KEY_ID,
    aws_secret_access_key=AWS_SECRET_ACCESS_KEY,
)

engine = create_engine(DATABASE_URL)

print('\n' + '=' * 50)

TABELAS = ['produtos', 'clientes', 'vendas', 'preco_competidores']
dataframes = {}

for tabela in TABELAS:
    print(f'Baixando {tabela}.parquet do DataLake')
    file_key = f'{tabela}.parquet'
    
    response = s3.get_object(Bucket=BUCKET_NAME, Key=file_key)
    parquet_bytes = response['Body'].read()

    dataframes[tabela] = pd.read_parquet(io.BytesIO(parquet_bytes))

    print(f'{tabela}: {len(dataframes[tabela])} linhas carregadas')

for tabela, df in dataframes.items():
    print(f'Salvando {tabela} no PostgresSQL')

    df.to_sql(
        tabela,
        engine,
        if_exists='replace',
        index=False,
    )

    print(f'{tabela}: {len(df)} linhas salvas no banco')

print('\n Verificação Final: ')

for tabela in TABELAS:
    df_verificacao = pd.read_sql_query(f'SELECT COUNT(*) as total FROM {tabela}', engine)
    total = df_verificacao['total'].iloc[0]
    print(f'{tabela}: {total} linhas no bancos')