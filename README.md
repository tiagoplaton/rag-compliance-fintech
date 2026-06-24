# RAG Compliance Fintech

Sistema RAG serverless para consultas regulatorias em fintechs. Analistas fazem perguntas sobre contratos, politicas e normas e recebem respostas com citacao da clausula exata, com trilha de auditoria completa e isolamento de dados por departamento.

## O problema

Fintechs sujeitas a auditorias do Banco Central precisam responder perguntas regulatorias com rastreabilidade: qual documento embasou a decisao, qual clausula foi usada, quem consultou e quando. Hoje esse processo e manual, lento e sujeito a erro.

## A solucao

Pipeline RAG com tres camadas de compliance:

- Trilha de auditoria imutavel: cada consulta grava um registro no S3 com Object Lock. Ninguem consegue deletar ou alterar.
- Isolamento por departamento com KMS: cada area tem sua propria chave de criptografia. Nem administradores conseguem ler documentos de outros departamentos.
- IAM dinamico via JWT: permissoes geradas em tempo real com base no token do usuario.

## Arquitetura

PDF para S3 com Object Lock, Lambda extrai e gera embeddings com Titan, vetores salvos no DynamoDB com criptografia KMS. Consulta chega via API Gateway com Cognito, Lambda busca similaridade e Claude responde com fonte citada. Tudo gravado no bucket de auditoria.

## Stack

- AWS Lambda Python 3.11
- Amazon S3 com Object Lock
- Amazon DynamoDB com KMS
- Amazon Bedrock Titan Embeddings e Claude
- AWS KMS chaves por departamento
- Amazon Cognito User Pools por departamento
- API Gateway com authorizer Cognito
- Terraform modular

## Estrutura
@'
# RAG Compliance Fintech

Sistema RAG serverless para consultas regulatorias em fintechs. Analistas fazem perguntas sobre contratos, politicas e normas e recebem respostas com citacao da clausula exata, com trilha de auditoria completa e isolamento de dados por departamento.

## O problema

Fintechs sujeitas a auditorias do Banco Central precisam responder perguntas regulatorias com rastreabilidade: qual documento embasou a decisao, qual clausula foi usada, quem consultou e quando. Hoje esse processo e manual, lento e sujeito a erro.

## A solucao

Pipeline RAG com tres camadas de compliance:

- Trilha de auditoria imutavel: cada consulta grava um registro no S3 com Object Lock. Ninguem consegue deletar ou alterar.
- Isolamento por departamento com KMS: cada area tem sua propria chave de criptografia. Nem administradores conseguem ler documentos de outros departamentos.
- IAM dinamico via JWT: permissoes geradas em tempo real com base no token do usuario.

## Arquitetura

PDF para S3 com Object Lock, Lambda extrai e gera embeddings com Titan, vetores salvos no DynamoDB com criptografia KMS. Consulta chega via API Gateway com Cognito, Lambda busca similaridade e Claude responde com fonte citada. Tudo gravado no bucket de auditoria.

## Stack

- AWS Lambda Python 3.11
- Amazon S3 com Object Lock
- Amazon DynamoDB com KMS
- Amazon Bedrock Titan Embeddings e Claude
- AWS KMS chaves por departamento
- Amazon Cognito User Pools por departamento
- API Gateway com authorizer Cognito
- Terraform modular

## Estrutura
## Deploy@'
# RAG Compliance Fintech

Sistema RAG serverless para consultas regulatorias em fintechs. Analistas fazem perguntas sobre contratos, politicas e normas e recebem respostas com citacao da clausula exata, com trilha de auditoria completa e isolamento de dados por departamento.

## O problema

Fintechs sujeitas a auditorias do Banco Central precisam responder perguntas regulatorias com rastreabilidade: qual documento embasou a decisao, qual clausula foi usada, quem consultou e quando. Hoje esse processo e manual, lento e sujeito a erro.

## A solucao

Pipeline RAG com tres camadas de compliance:

- Trilha de auditoria imutavel: cada consulta grava um registro no S3 com Object Lock. Ninguem consegue deletar ou alterar.
- Isolamento por departamento com KMS: cada area tem sua propria chave de criptografia. Nem administradores conseguem ler documentos de outros departamentos.
- IAM dinamico via JWT: permissoes geradas em tempo real com base no token do usuario.

## Arquitetura

PDF para S3 com Object Lock, Lambda extrai e gera embeddings com Titan, vetores salvos no DynamoDB com criptografia KMS. Consulta chega via API Gateway com Cognito, Lambda busca similaridade e Claude responde com fonte citada. Tudo gravado no bucket de auditoria.

## Stack

- AWS Lambda Python 3.11
- Amazon S3 com Object Lock
- Amazon DynamoDB com KMS
- Amazon Bedrock Titan Embeddings e Claude
- AWS KMS chaves por departamento
- Amazon Cognito User Pools por departamento
- API Gateway com authorizer Cognito
- Terraform modular

## Estrutura
rag-compliance-fintech/

├── infra/

│   ├── main.tf

│   ├── variables.tf

│   ├── outputs.tf

│   └── modules/

│       ├── storage/

│       ├── security/

│       ├── auth/

│       ├── ai/

│       └── api/

├── lambdas/

│   ├── ingest/

│   └── query/

└── README.md

## Deploy
cd lambdas/ingest

python -m pip install pypdf -t .

Compress-Archive -Path * -DestinationPath package.zip
cd ../query

Compress-Archive -Path handler.py -DestinationPath package.zip
cd ../../infra

terraform init

terraform apply

## Decisoes de arquitetura

S3 Object Lock em modo COMPLIANCE garante que nem o root da conta consegue apagar registros dentro do periodo definido. KMS por departamento significa que se uma Lambda for comprometida, so os documentos daquele departamento ficam expostos. IAM dinamico via JWT elimina a necessidade de criar roles separadas por departamento.

## Destruir infraestrutura
cd infra

terraform destroy

Atencao: buckets com Object Lock nao podem ser deletados enquanto houver objetos dentro do periodo de retencao.
