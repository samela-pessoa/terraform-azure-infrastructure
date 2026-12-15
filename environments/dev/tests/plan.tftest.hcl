mock_provider "azurerm" {}

variables {
  # chave descartável, só para o teste
  ssh_public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDBHiuRJofo/fjv2Gid83KGPRdVUDj8Mbl/CU60FyYP1QLfzyrC0ItXgSxM0ffJfDP6RmyYjY85i+bexDqm4ibbgLla6wo5JrWJmAMlkRgLS1sYKS/jD7nWXqr4TkZ6NjmqS6Muxs3R/STfXsg0kSav5PoRRz9Ban1AFn8JuAc+gbWL59/0DCGWsVNl/8OZTbNNEm3aqVANVZu5u3HJy0skHE7n5pmFfgcVIXhNin1SLiheDUV/YXKLZLlKYi7M8sl7u3V8M6CczwygODsEBtHp8G7wu87MX3U3uhNl8o9w74LkQBohFpn+dqQZc27D9OB6HhlPG6oOS52pEeEo+BBew6+Yk5x+WTeQ3woZBpCAWvNZ8buehsQQNhmdbEPyVxtuC7i0cU0zW3jxd/M7riP5Atf5vNC8je0/4Yg+7lNUoaZp+GOmiL/jMDKrbIpvaHCxIqzfKEzZ620ygvIofeet4CfHsqboAs942hvOVuO+oczjQCkxUNGPw4rP+fxj6DM= exemplo"
}

run "plan_dev" {
  command = plan

  assert {
    condition     = length(module.virtual_network.subnet_ids) == 2
    error_message = "Esperadas duas subnets."
  }

  assert {
    condition     = length(module.linux_virtual_machine.linux_virtual_machine_ids) == 1
    error_message = "Esperada uma VM."
  }

  assert {
    condition     = length(module.kubernetes_cluster.kubernetes_cluster_ids) == 1
    error_message = "Esperado um cluster."
  }
}
