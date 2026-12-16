variable "route_servers" {
  description = <<EOT
Map of route_servers, attributes below
Required:
    - location
    - name
    - public_ip_address_id
    - resource_group_name
    - sku
    - subnet_id
Optional:
    - branch_to_branch_traffic_enabled
    - hub_routing_preference
    - tags
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location                         = string
    name                             = string
    public_ip_address_id             = string
    resource_group_name              = string
    sku                              = string
    subnet_id                        = string
    branch_to_branch_traffic_enabled = optional(bool)
    hub_routing_preference           = optional(string)
    tags                             = optional(map(string))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.route_servers : (
        (length(v.name) > 0) && (length(v.name) >= 1 && length(v.name) <= 80) && (can(regex("^[A-Za-z\\d][A-Za-z\\d.\\-_]*[A-Za-z\\d_]$", v.name)))
      )
    ])
    error_message = "all of: must not be empty; must be between 1 and 80 characters; The name must begin with a letter or number, end with a letter, number or underscore, and may contain only letters, numbers, underscores, periods, or hyphens."
  }
  validation {
    condition = alltrue([
      for k, v in var.route_servers : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.route_servers : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.route_servers : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.route_servers : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.route_servers : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.route_servers : (
        contains(["Standard"], v.sku)
      )
    ])
    error_message = "must be one of: \"Standard\""
  }
  validation {
    condition = alltrue([
      for k, v in var.route_servers : (
        can(regex("^(/[^/]+/[^/]+)+$", v.public_ip_address_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.route_servers : (
        can(regex("^(/[^/]+/[^/]+)+$", v.subnet_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.route_servers : (
        v.hub_routing_preference == null || (contains(["ASPath", "ExpressRoute", "VpnGateway"], v.hub_routing_preference))
      )
    ])
    error_message = "must be one of: \"ASPath\", \"ExpressRoute\", \"VpnGateway\""
  }
  validation {
    condition = alltrue([
      for k, v in var.route_servers : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

