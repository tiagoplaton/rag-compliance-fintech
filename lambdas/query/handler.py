import json
import boto3
import os
from datetime import datetime

bedrock = boto3.client("bedrock-runtime", region_name=os.environ["REGION"])
dynamodb = boto3.resource("dynamodb", region_name=os.environ["REGION"])
s3 = boto3.client("s3")

def get_embedding(text):
    response = bedrock.invoke_model(
        modelId="amazon.titan-embed-text-v1",
        body=json.dumps({"inputText": text})
    )
    return json.loads(response["body"].read())["embedding"]

def cosine_similarity(a, b):
    dot = sum(x*y for x, y in zip(a, b))
    mag_a = sum(x**2 for x in a) ** 0.5
    mag_b = sum(x**2 for x in b) ** 0.5
    return dot / (mag_a * mag_b) if mag_a and mag_b else 0

def buscar_chunks(emb, table, dept, top_k=3):
    resp = table.scan(
        FilterExpression="begins_with(dept_doc_id, :prefix)",
        ExpressionAttributeValues={":prefix": dept + "#"}
    )
    items = resp.get("Items", [])
    scored = [(cosine_similarity(emb, json.loads(i["embedding"])), i["text"], i["source"]) for i in items]
    scored.sort(reverse=True)
    return scored[:top_k]

def lambda_handler(event, context):
    claims = event.get("requestContext", {}).get("authorizer", {}).get("claims", {})
    dept = claims.get("custom:department", "geral")
    usuario = claims.get("email", "anonimo")

    body = json.loads(event.get("body", "{}"))
    pergunta = body.get("pergunta", "")

    if not pergunta:
        return {"statusCode": 400, "body": json.dumps({"erro": "pergunta obrigatoria"})}

    table = dynamodb.Table(os.environ["TABLE_NAME"])
    emb = get_embedding(pergunta)
    chunks = buscar_chunks(emb, table, dept)

    if not chunks:
        return {"statusCode": 200, "body": json.dumps({"resposta": "Nenhum documento encontrado para seu departamento."})}

    contexto = "\n\n".join([f"Trecho de {s}:\n{t}" for _, t, s in chunks])
    prompt = f"Voce e um assistente de compliance financeiro. Responda apenas com base nos trechos abaixo e cite a fonte.\n\n{contexto}\n\nPergunta: {pergunta}\n\nResposta:"

    r = bedrock.invoke_model(
        modelId="anthropic.claude-3-sonnet-20240229-v1:0",
        body=json.dumps({"anthropic_version": "bedrock-2023-05-31", "max_tokens": 1024, "messages": [{"role": "user", "content": prompt}]})
    )
    resposta = json.loads(r["body"].read())["content"][0]["text"]

    s3.put_object(
        Bucket=os.environ["AUDIT_BUCKET"],
        Key=f"query/{dept}/{datetime.utcnow().isoformat()}/{usuario}.json",
        Body=json.dumps({
            "action": "query",
            "department": dept,
            "usuario": usuario,
            "pergunta": pergunta,
            "fontes": list(set([s for _, _, s in chunks])),
            "timestamp": datetime.utcnow().isoformat()
        })
    )

    return {
        "statusCode": 200,
        "body":