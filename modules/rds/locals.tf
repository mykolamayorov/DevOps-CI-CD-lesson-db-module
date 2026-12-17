locals {
  engine_major_version = var.engine_version == null ? null : split(".", var.engine_version)[0]

  mysql_family_version = (
    var.engine_version == null
    ? "8.0"
    : (
      startswith(var.engine_version, "5.7") ? "5.7" :
      startswith(var.engine_version, "8.0") ? "8.0" :
      startswith(var.engine_version, "8.4") ? "8.4" :
      startswith(var.engine_version, "9.7") ? "9.7" :
      null
    )
  )

  default_parameter_group_family = (
    var.use_aurora
    ? (
      var.engine == "postgres"
      ? "aurora-postgresql${coalesce(local.engine_major_version, "16")}"
      : "aurora-mysql${local.mysql_family_version}"
    )
    : (
      var.engine == "postgres"
      ? "postgres${coalesce(local.engine_major_version, "16")}"
      : "mysql${local.mysql_family_version}"
    )
  )

  parameter_group_family = coalesce(
    var.parameter_group_family,
    local.default_parameter_group_family
  )
}
