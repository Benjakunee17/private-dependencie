# function start ecs
resource "huaweicloud_fgs_function" "start_ecs" {
  name        = "auto-start-ecs-functiongraph-test"
  app         = "default"
  description = "auto start ECS by tag (Terraform)"

  runtime = "Python3.9"
  handler = "main.handler"

  memory_size = 256
  timeout     = 30

  code_type = "zip"
  func_code = filebase64("${path.module}/lambda-code/start-ecs/main.zip")

  functiongraph_version = "v2"
  agency                = "fg-ecs-automation"

  # 🔗 ผูก private dependency version เข้ามา
  //depend_list = data.huaweicloud_fgs_dependency_versions.ecs_common_dep.versions[*].id

  user_data = jsonencode({
    HUAWEI_ACCESS_KEY = var.access_key
    HUAWEI_SECRET_KEY = var.secret_key
    HUAWEI_PROJECT_ID = var.project_id
    HUAWEI_REGION     = var.region

    schedule_key      = "AutomaticStartStopSchedule"
    schedule_value    = "Enabled"
    environment_key   = "Environment"
    environment_value = "non-prod"
  })
}


# function stop ecs (เวอร์ชันใหม่)
resource "huaweicloud_fgs_function" "stop_ecs" {
  name        = "auto-stop-ecs-functiongraph-test-v2"  # 👈 เปลี่ยนชื่อใหม่
  app         = "default"
  description = "auto stop ECS by tag (Terraform)"

  runtime = "Python3.9"
  handler = "main.handler"

  memory_size = 256
  timeout     = 30

  code_type = "zip"
  # 👇 ตอนนี้จะกลับมาใช้ zip ของ stop-ecs ตามที่เตรียมไว้
  func_code = filebase64("${path.module}/lambda-code/stop-ecs/main.zip")

  functiongraph_version = "v2"
  agency                = "fg-ecs-automation"

  //depend_list = data.huaweicloud_fgs_dependency_versions.ecs_common_dep.versions[*].id

  user_data = jsonencode({
    HUAWEI_ACCESS_KEY = var.access_key
    HUAWEI_SECRET_KEY = var.secret_key
    HUAWEI_PROJECT_ID = var.project_id
    HUAWEI_REGION     = var.region

    schedule_key      = "AutomaticStartStopSchedule"
    schedule_value    = "Enabled"
    environment_key   = "Environment"
    environment_value = "non-prod"
  })
}
