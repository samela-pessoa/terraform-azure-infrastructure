# terraform-azure-infrastructure

[![validar](https://github.com/samela-pessoa/terraform-azure-infrastructure/actions/workflows/validar.yml/badge.svg)](https://github.com/samela-pessoa/terraform-azure-infrastructure/actions/workflows/validar.yml)

Ambiente `dev` em Azure com rede, máquina virtual e AKS privado, montado com os módulos de [terraform-azure-modules](https://github.com/samela-pessoa/terraform-azure-modules). Os nomes e valores são fictícios.

## Arquitetura

![Ambiente dev em Azure: VNet com uma subnet para a VM e outra para o AKS privado, saída pelo Load Balancer](docs/arquitetura.drawio.svg)

> Arquitetura proposta, desenhada a partir do código. Ainda sem `apply`. Nenhuma seta entra a partir da internet: a VM não tem IP público e a API do AKS é privada.

## Decisões

| Decisão | Motivo | Limite ou troca |
|---|---|---|
| API do AKS privada | A administração do cluster não fica exposta na internet | `kubectl` só funciona de dentro da VNet, por exemplo pela VM |
| VM sem IP público | Reduz a superfície de ataque | O acesso exige Bastion, VPN ou `az vm run-command`. Bastion e VPN não estão neste ambiente |
| `Network Contributor` só na subnet do AKS | Privilégio mínimo: a identidade do cluster não altera o resto da rede | Cada subnet nova do cluster precisa da própria atribuição |
| Saída padrão do Azure na subnet da VM | Evita o custo de um NAT Gateway em `dev` | O IP de saída pode mudar. Em produção, a recomendação é NAT Gateway e subnet privada |
| Estado remoto com Microsoft Entra ID | Dispensa a chave da storage account | Quem executa precisa de permissão de dados no container |
| Ambiente escrito em JSON (`.tf.json`) | Formato escolhido por quem mantém, por ser mais fácil de editar | O `terraform fmt` não confere esses arquivos, e as expressões ficam em texto, como `${var.nome}` |
| Módulos fixados em `v1.0.0` | Uma mudança no módulo só chega aqui quando a tag é trocada | A atualização é manual |

A integração do AKS com Microsoft Entra ID não está configurada neste ambiente.

## Estrutura

```text
.github/workflows/validar.yml  # lint, validate e testes em push e pull request para a main
docs/arquitetura.drawio.svg    # desenho da arquitetura, abre e edita no draw.io
environments/dev/
├── main.tf.json               # módulos e ligações entre eles
├── providers.tf.json          # versão do Terraform e do provider
├── .terraform.lock.hcl        # versão e hash exatos do provider
├── backend.tf.json            # estado remoto
├── terraform.tfvars.json      # valores do ambiente
└── tests/plan.tftest.hcl      # plan com provider simulado
```

Um ambiente novo é uma pasta nova em `environments/`, com o próprio estado e os próprios valores.

Os nomes seguem `<tipo>-<aplicação>-<ambiente>`. As tags `empresa`, `produto`, `aplicacao`, `owner`, `centro-custo`, `ambiente` e `managed-by` são montadas uma vez em `locals`.

## Como usar

Para validar, sem login na cloud (Terraform 1.10 ou mais novo):

```bash
cd environments/dev
terraform init -backend=false
terraform validate
terraform test
```

Para aplicar, faça login com `az login`, crie o resource group, a storage account e o container do estado e ajuste `backend.tf.json`. O `apply` gera custo.

```bash
export ARM_SUBSCRIPTION_ID="<id-da-subscription>"
export TF_VAR_ssh_public_key="$(cat ~/.ssh/id_rsa.pub)"
terraform init
terraform plan -out=tfplan
terraform apply tfplan
```

## Status

| Etapa | Situação |
|---|---|
| Código do ambiente `dev` | Implementado |
| `validate` e `test` com provider simulado | Validado |
| `plan` e `apply` em uma conta Azure | Ainda não executado |

O `terraform fmt` não confere arquivos `.tf.json`. Aqui, o lint cobre só o arquivo de teste, e o `validate` confere a configuração.

## Repositórios relacionados

- [terraform-azure-modules](https://github.com/samela-pessoa/terraform-azure-modules): módulos usados aqui.
- [infrastructure-terraform-ci-cd](https://github.com/samela-pessoa/infrastructure-terraform-ci-cd): pipeline de criação e destruição. O workflow deste repositório usa o mesmo script para lint, validate e testes.
