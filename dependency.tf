# -----------------------------
# 1) OBS bucket สำหรับเก็บ ZIP dependency
# -----------------------------
resource "huaweicloud_obs_bucket" "fgs_dep_bucket" {
  bucket = "fgs-deps-${var.project_id}"  # ต้องไม่ซ้ำทั้ง region, เป็นตัวเล็ก
  acl    = "private"
}

# -----------------------------
# 2) อัปโหลดไฟล์ ZIP dependency ขึ้น OBS
#    (แน่ใจว่าไฟล์นี้มีอยู่จริงใน path นี้)
#    ./lambda-code/huaweicloudsdk_ecs_core_py3.9.zip
# -----------------------------
resource "huaweicloud_obs_bucket_object" "ecs_common_dep_zip" {
  bucket = huaweicloud_obs_bucket.fgs_dep_bucket.bucket
  key    = "deps/huaweicloudsdk_ecs_core_py3.9.zip"

  # ถ้า zip อยู่ใน lambda-code/deps ให้แก้ path ตรงนี้ให้ตรง
  # ตัวอย่างตอนนี้: zip อยู่ใน lambda-code/
  source = "${path.module}/lambda-code/huaweicloudsdk_ecs_core_py3.9.zip"
}

# -----------------------------
# 3) สร้าง FunctionGraph Dependency จากไฟล์ใน OBS
# -----------------------------
resource "huaweicloud_fgs_dependency" "ecs_common_dep" {
  name    = "huaweicloudsdk_ecs_core_py3.9"
  runtime = "Python3.9"

  link = format(
    "https://%s.obs.%s.myhuaweicloud.com/%s",
    huaweicloud_obs_bucket.fgs_dep_bucket.bucket,
    var.region,
    huaweicloud_obs_bucket_object.ecs_common_dep_zip.key
  )
}

# -----------------------------
# 4) ดึง dependency (ระดับ package) ตามชื่อ
# -----------------------------
data "huaweicloud_fgs_dependencies" "ecs_common_dep" {
  type = "private"
  name = huaweicloud_fgs_dependency.ecs_common_dep.name

  # กันไม่ให้ data วิ่งก่อน resource สร้างเสร็จ
  depends_on = [huaweicloud_fgs_dependency.ecs_common_dep]
}

# -----------------------------
# 5) ดึง dependency "version id"
#    ตรงนี้แหละที่เอาไปใส่ depend_list
# -----------------------------
data "huaweicloud_fgs_dependency_versions" "ecs_common_dep" {
  dependency_id = data.huaweicloud_fgs_dependencies.ecs_common_dep.packages[0].id
  version       = 1  # ถ้าใน Console เป็น version อื่น ให้แก้เลขนี้ให้ตรง
}

# (ถ้าอยาก debug ดู id)
# output "ecs_dep_version_ids" {
#   value = data.huaweicloud_fgs_dependency_versions.ecs_common_dep.versions[*].id
# }
