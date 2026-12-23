import json
import os

import boto3
from sqlalchemy.engine import URL


def get_database_url():
    # Preserve existing local development configuration.
    database_url = os.getenv("DATABASE_URL")
    if database_url:
        return database_url

    # Read configuration supplied to the backend container.
    secret_arn = os.environ["RDS_SECRET_ARN"]
    proxy_host = os.environ["RDS_PROXY_HOST"]
    region = os.getenv("AWS_REGION", "ap-southeast-2")
    database_name = os.getenv("DB_NAME", "employee_management")

    # Retrieve credentials using EKS Pod Identity.
    client = boto3.client("secretsmanager", region_name=region)
    response = client.get_secret_value(SecretId=secret_arn)
    secret = json.loads(response["SecretString"])

    # Build a PostgreSQL connection URL without exposing the password.
    return URL.create(
        drivername="postgresql+psycopg2",
        username=secret["username"],
        password=secret["password"],
        host=proxy_host,
        port=5432,
        database=database_name,
        query={"sslmode": "require"},
    )
