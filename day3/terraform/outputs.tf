# TODO Day 3 · Part A ขั้น A.1 (day3/run.sh ใช้ backoffice_url)
#   web_public_ip  = public IP ของเครื่อง "web"   (module.web.public_ips["web"])
#   db_public_ip   = public IP ของเครื่อง "db"
#   db_private_ip  = private IP ของเครื่อง "db"   (module.db.private_ips["db"])
#   backoffice_url = "http://<web public ip>/"
output "urls" {
    value = {for k, v in cloudflare_cloudflare_dns_record.shop: k => "https:${v.name}/"}
}

output "web_public_ips" {
  value = var.web_count > 0 ? module.web[0].public_ips : {}
}