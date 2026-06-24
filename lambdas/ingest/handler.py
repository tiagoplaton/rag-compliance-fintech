import json
import boto3
import os
from pypdf import PdfReader
from io import BytesIO
from datetime import datetime

s3 = boto3.client('s3')
bedrock = boto3.client('bedrock-runtime', region_name=os.environ['REGION'])
dynamodb = boto3.resource('dynamodb', region_name=os.environ['REGION'])

def get_embedding(text):
    response = bedrock.invoke_model(
        modelId='amazon.titan-embed-text-v1',
        body=json.dumps({'inputText': text})
    )
    return json.loads(response['body'].read())['embedding']

def chunk_text(text, chunk_size=500, overlap=50):
    words = text.split()
    chunks = []
    i = 0
    while i < len(words):
        chunks.append(' '.join(words[i:i+chunk_size]))
        i += chunk_size - overlap
    return chunks

def lambda_handler(event, context):
    bucket = event['Records'][0]['s3']['bucket']['name']
    key = event['Records'][0]['s3']['object']['key']
    dept = key.split('/')[0]

    print(f"Processando: {key} | Departamento: {dept}")

    pdf_bytes = s3.get_object(Bucket=bucket, Key=key)['Body'].read()
    reader = PdfReader(BytesIO(pdf_bytes))
    full_text = ' '.join([page.extract_text() for page in reader.pages])

    chunks = chunk_text(full_text)
    table = dynamodb.Table(os.environ['TABLE_NAME'])

    for i, chunk in enumerate(chunks):
        embedding = get_embedding(chunk)
        table.put_item(Item={
            'dept_doc_id': f"{dept}#{key}",
            'chunk_id': str(i).zfill(5),
            'text': chunk,
            'embedding': json.dumps(embedding),
            'source': key,
            'department': dept
        })

    s3.put_object(
        Bucket=os.environ['AUDIT_BUCKET'],
        Key=f"ingest/{dept}/{datetime.utcnow().isoformat()}/{key.replace('/','_')}.json",
        Body=json.dumps({
            'action': 'ingest',
            'department': dept,
            'document': key,
            'chunks': len(chunks),
            'timestamp': datetime.utcnow().isoformat()
        })
    )

    return {'statusCode': 200, 'body': json.dumps(f'{len(chunks)} chunks processados')}