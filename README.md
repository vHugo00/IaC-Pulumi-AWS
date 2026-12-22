# IaC com Pulumi e AWS

Infraestrutura do projeto da pós-graduação, escrita em TypeScript com Pulumi.

## Recursos

| Recurso | Nome | Observação |
| --- | --- | --- |
| Bucket S3 | `vhugo00-iac-<stack>` | |
| Repositório ECR | `vhugo00-iac-<stack>-ecr` | Tags imutáveis e scan no push |
| Regra de limpeza do ECR | | Mantém as 10 imagens mais recentes |

## Requisitos

- Node.js 24
- pnpm 11 ou superior
- Pulumi CLI com login no Pulumi Cloud (`pulumi login`)
- Credenciais da AWS configuradas

## Como usar

```bash
pnpm install
pulumi stack select vHugo00-org/stg
pulumi preview
pulumi up
```

## Pipeline

| Evento | Comando |
| --- | --- |
| Pull request para a `main` | `pulumi preview`, com o resultado comentado no PR |
| Push na `main` | `pulumi up` |

Configuração necessária no GitHub, em Settings > Secrets and variables > Actions:

| Tipo | Nome |
| --- | --- |
| Secret | `PULUMI_ACCESS_TOKEN` |
| Secret | `AWS_ACCESS_KEY_ID` |
| Secret | `AWS_SECRET_ACCESS_KEY` |
| Variable | `AWS_REGION` |
