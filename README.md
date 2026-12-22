# IaC com Pulumi e AWS

Infraestrutura do projeto da pós-graduação, escrita em TypeScript com Pulumi.

## Recursos

| Recurso | Nome | Observação |
| --- | --- | --- |
| Bucket S3 | `vhugo00-iac-<stack>` | |
| Bucket S3 | `vhugo00-iac-<stack>-assets` | |
| Repositório ECR | `vhugo00-iac-<stack>-ecr` | Tags imutáveis e scan no push |
| Regra de limpeza do ECR | | Mantém as 10 imagens mais recentes |

## Requisitos

- Node.js 24
- pnpm 11 ou superior
- Pulumi CLI
- Credenciais da AWS configuradas

## Como usar

```bash
export PULUMI_CONFIG_PASSPHRASE="<passphrase>"
pnpm install
pulumi preview --stack stg
pulumi up --stack stg
```

## State

O state fica no bucket `vhugo00-iac-state`, com versionamento e acesso público bloqueado. Esse bucket é criado fora do Pulumi, para que um `destroy` não apague o próprio state.

A migração do Pulumi Cloud para o S3 é feita uma única vez:

```bash
export PULUMI_CONFIG_PASSPHRASE="<passphrase>"
./scripts/migrate-state.sh
```

O script grava o `encryptionsalt` em `Pulumi.stg.yaml`, que precisa ir para o repositório. O stack no Pulumi Cloud não é alterado.

## Pipeline

| Evento | O que acontece |
| --- | --- |
| Pull request para a `main` | `pulumi preview`, com o resultado comentado no PR |
| Push na `main` | `pulumi up` |
| Workflow manual `Pulumi Destroy` | `pulumi destroy`, depois de digitar `stg` para confirmar |

Secrets necessários no GitHub, em Settings > Secrets and variables > Actions:

- `AWS_ACCESS_KEY_ID`
- `AWS_SECRET_ACCESS_KEY`
- `PULUMI_CONFIG_PASSPHRASE`

## Removendo recursos

Para remover um recurso, apague o código dele em `index.ts` e abra um pull request. O preview mostra o que será apagado, e o merge aplica.

Para remover tudo, rode o workflow `Pulumi Destroy`. Buckets e repositórios ECR com conteúdo precisam ser esvaziados antes.
