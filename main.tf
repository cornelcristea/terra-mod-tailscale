# https://registry.terraform.io/providers/tailscale/tailscale/latest/docs/resources/null_resource
resource "null_resource" "auth_key" {
  for_each = var.tailscale_tailnet_keys == null ? {} : var.tailscale_tailnet_keys

  # Save tailnet key in a file to be used by other tools (e.g. Ansible)
  provisioner "local-exec" {
    command = <<-EOT
      printf '%s: %s\n' "$TAILSCALE_KEY_NAME" "$TAILSCALE_KEY" >> tailscale.key
    EOT

    environment = {
      TAILSCALE_KEY_NAME = each.key
      TAILSCALE_KEY      = tailscale_tailnet_key.this[each.key].key
    }
  }
}

# https://registry.terraform.io/providers/tailscale/tailscale/latest/docs/resources/acl
resource "tailscale_acl" "this" {
  count = var.tailscale_acl.acl == null ? 0 : 1

  acl                        = var.tailscale_acl.acl
  overwrite_existing_content = var.tailscale_acl.overwrite_existing_content
  reset_acl_on_destroy       = var.tailscale_acl.reset_acl_on_destroy
}

# https://registry.terraform.io/providers/tailscale/tailscale/latest/docs/resources/dns_configuration
resource "tailscale_dns_configuration" "this" {
  count = anytrue([
    for value in values(var.tailscale_dns_configuration) :
    value != null
  ]) ? 1 : 0

  dynamic "nameservers" {
    for_each = var.tailscale_dns_configuration.nameservers == null ? [] : var.tailscale_dns_configuration.nameservers

    content {
      address            = nameservers.value.address
      use_with_exit_node = nameservers.value.use_with_exit_node
    }
  }

  dynamic "split_dns" {
    for_each = var.tailscale_dns_configuration.split_dns == null ? {} : var.tailscale_dns_configuration.split_dns

    content {
      domain = split_dns.key

      dynamic "nameservers" {
        for_each = split_dns.value

        content {
          address            = nameservers.value.address
          use_with_exit_node = nameservers.value.use_with_exit_node
        }
      }
    }
  }

  magic_dns          = var.tailscale_dns_configuration.magic_dns
  override_local_dns = var.tailscale_dns_configuration.override_local_dns
  search_paths       = var.tailscale_dns_configuration.search_paths
}

# https://registry.terraform.io/providers/tailscale/tailscale/latest/docs/resources/tailnet_key
resource "tailscale_tailnet_key" "this" {
  for_each = var.tailscale_tailnet_keys == null ? {} : var.tailscale_tailnet_keys

  description         = each.value.description
  ephemeral           = each.value.ephemeral
  expiry              = each.value.expiry
  preauthorized       = each.value.preauthorized
  recreate_if_invalid = each.value.recreate_if_invalid
  reusable            = each.value.reusable
  tags                = each.value.tags
}

# https://registry.terraform.io/providers/tailscale/tailscale/latest/docs/resources/tailnet_settings
resource "tailscale_tailnet_settings" "this" {
  count = anytrue([
    for value in values(var.tailscale_tailnet_settings) :
    value != null
  ]) ? 1 : 0

  acls_external_link                          = var.tailscale_tailnet_settings.acls_external_link
  acls_externally_managed_on                  = var.tailscale_tailnet_settings.acls_externally_managed_on
  devices_approval_on                         = var.tailscale_tailnet_settings.devices_approval_on
  devices_auto_updates_on                     = var.tailscale_tailnet_settings.devices_auto_updates_on
  devices_key_duration_days                   = var.tailscale_tailnet_settings.devices_key_duration_days
  https_enabled                               = var.tailscale_tailnet_settings.https_enabled
  posture_identity_collection_on              = var.tailscale_tailnet_settings.posture_identity_collection_on
  users_approval_on                           = var.tailscale_tailnet_settings.users_approval_on
  users_role_allowed_to_join_external_tailnet = var.tailscale_tailnet_settings.users_role_allowed_to_join_external_tailnet
}
