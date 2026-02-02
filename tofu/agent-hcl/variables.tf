###############################################################################
# Variables for the HCL Agent
#
# Note: Platform values (bucket, role, model) come from remote state,
# not from variables. This eliminates the need for tfvars generation.
###############################################################################

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "demo"
}
