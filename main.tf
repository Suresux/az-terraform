data "azurerm_resource_group" "existing" {
  name = var.resource_group_name
}

module "appservice_plan" {
  source              = "./modules/appservice-plan"
  name                = var.app_service_plan_name
  resource_group_name = data.azurerm_resource_group.existing.name
  location            = var.location
  os_type             = "Linux"
  sku_name            = "B1"
}

module "acr" {
  source              = "./modules/acr"
  name                = var.acr_name
  resource_group_name = data.azurerm_resource_group.existing.name
  location            = var.location
  sku                 = "Basic"
  admin_enabled       = false
}

module "webapp" {
  source              = "./modules/webapp"
  name                = var.web_app_name
  resource_group_name = data.azurerm_resource_group.existing.name
  location            = var.location
  service_plan_id     = module.appservice_plan.id
  acr_login_server    = module.acr.login_server
  container_image     = var.container_image_name
}

module "webapp_acr_pull" {
  source       = "./modules/webapp-role-pull-assignment"
  acr_id       = module.acr.id
  principal_id = module.webapp.principal_id
}
