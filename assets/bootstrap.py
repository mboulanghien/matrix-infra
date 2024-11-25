import boto3
import psycopg2
import json

def get_secret(secret_name, region_name="eu-west-3"):
    client = boto3.client("secretsmanager", region_name=region_name)
    
    try:
        get_secret_value_response = client.get_secret_value(SecretId=secret_name)
        secret = json.loads(get_secret_value_response["SecretString"])
        return secret
    except Exception as e:
        raise Exception(f"Unable to retrieve secret: {str(e)}")

def lambda_handler(event, context):
    
    secret_name = event.get('rds_credentials_secret')
    region_name = event.get('region_name')

    secret = get_secret(secret_name, region_name)
    db_user = secret["username"]
    db_password = secret["password"]

    database = event.get('database')
    db_host = event.get('db_host')
    
    connection = psycopg2.connect(user = db_user,
                                password = db_password,
                                host = db_host, port=5432)
    
    connection.autocommit = True
    cursor = connection.cursor()
    try:
        cursor.execute(f"CREATE DATABASE {database} ENCODING 'UTF8' LC_COLLATE='C' LC_CTYPE='C' TEMPLATE = template0;")
        return {
            'statusCode': 200,
            'body': 'Database created successfully'
        }
    except Exception as e:
        return {
            'statusCode': 500,
            'body': f"Error: {str(e)}"
        }
    finally:
        cursor.close()
        connection.close()
