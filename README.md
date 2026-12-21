# terra-mod-tailscale

This module manages a Tailscale tailnet policy, auth keys, DNS configuration,
and tailnet settings. Configure the Tailscale provider in the calling
configuration.

## Usage

```hcl
module "tailscale" {
  source = "git::https://github.com/cornelcristea/terra-mod-tailscale.git?ref=main"

  tailscale_acl = {
    acl = jsonencode({
      tagOwners = {
        "tag:terraform" = ["autogroup:admin"]
      }
      autoApprovers = {
        routes = {
          "192.168.1.0/24" = ["tag:terraform"]
        }
      }
      grants = [
        {
          src = ["*"]
          dst = ["*"]
          ip  = ["*"]
        }
      ]
    })
    overwrite_existing_content = true
    reset_acl_on_destroy       = true
  }

  tailscale_tailnet_keys = {
    automation = {
      description   = "Managed by Terraform"
      reusable      = true
      preauthorized = true
      tags          = ["tag:terraform"]
    }
  }

  tailscale_dns_configuration = {
    magic_dns    = true
    search_paths = ["example.internal"]
    nameservers = [
      {
        address = "192.168.1.1"
      }
    ]
  }

  tailnet_settings = {
    devices_approval_on = true
    https_enabled       = true
  }
}
```

`tailscale_acl.acl` is a complete Tailscale policy document. Use
`jsonencode(...)` for an HCL object or pass HuJSON text directly as a string.
The policy can include supported sections such as `acls`, `grants`,
`tagOwners`, and `autoApprovers`.

Each module instance manages one ACL policy, one DNS configuration, optional
tailnet settings, and any number of auth keys. Omit the ACL, DNS, or settings
values to leave that resource type unmanaged. Omitted DNS nameserver and
split-DNS collections are treated as empty.

Each module instance manages one provider-selected tailnet. To manage multiple
tailnets, configure aliased Tailscale providers and instantiate this module
once per tailnet.

## Inputs

| Name | Type | Description |
| --- | --- | --- |
| `tailscale_acl` | Object | One tailnet ACL policy and resource options. |
| `tailscale_tailnet_keys` | Map of objects | Auth key configuration keyed by local identifier. |
| `tailscale_dns_configuration` | Object | One tailnet DNS configuration, including nameservers and split DNS. |
| `tailnet_settings` | Object | Tailnet-wide settings. |

Auth key details are also written by the module's local provisioner to
`tailscale_auth_keys.txt` in the working directory. Protect that file as a
secret.

## Tests

Run the module's OpenTofu tests from this directory:

```sh
source ./tests/test.sh
```