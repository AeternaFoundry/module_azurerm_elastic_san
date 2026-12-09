variable "elastic_sans" {
  description = <<EOT
Map of elastic_sans, attributes below
Required:
    - base_size_in_tib
    - location
    - name
    - resource_group_name
    - sku (block):
        - name (required)
        - tier (optional)
Optional:
    - extended_size_in_tib
    - tags
    - zones
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    base_size_in_tib     = number
    location             = string
    name                 = string
    resource_group_name  = string
    extended_size_in_tib = optional(number)
    tags                 = optional(map(string))
    zones                = optional(set(string))
    sku = object({
      name = string
      tier = optional(string)
    })
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.elastic_sans : (
        can(regex("^[a-z0-9][a-z0-9_-]{1,22}[a-z0-9]$", v.name))
      )
    ])
    error_message = "[from validate.ElasticSanName: must match ^[a-z0-9][a-z0-9_-]{1,22}[a-z0-9]$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.elastic_sans : (
        !can(regex("^[a-z0-9][a-z0-9_-]{1,22}[a-z0-9]$", v.name))
      )
    ])
    error_message = "[from validate.ElasticSanName: must not match ^[a-z0-9][a-z0-9_-]{1,22}[a-z0-9]$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.elastic_sans : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.elastic_sans : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.elastic_sans : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.elastic_sans : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.elastic_sans : (
        v.zones == null || (alltrue([for x in v.zones : length(x) > 0]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.elastic_sans : (
        v.base_size_in_tib >= 1 && v.base_size_in_tib <= 100
      )
    ])
    error_message = "must be between 1 and 100"
  }
  validation {
    condition = alltrue([
      for k, v in var.elastic_sans : (
        v.extended_size_in_tib == null || (v.extended_size_in_tib >= 1 && v.extended_size_in_tib <= 100)
      )
    ])
    error_message = "must be between 1 and 100"
  }
  validation {
    condition = alltrue([
      for k, v in var.elastic_sans : (
        contains(["Premium_LRS", "Premium_ZRS"], v.sku.name)
      )
    ])
    error_message = "must be one of: Premium_LRS, Premium_ZRS"
  }
  validation {
    condition = alltrue([
      for k, v in var.elastic_sans : (
        v.sku.tier == null || (contains(["Premium"], v.sku.tier))
      )
    ])
    error_message = "must be one of: Premium"
  }
  validation {
    condition = alltrue([
      for k, v in var.elastic_sans : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 5 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

