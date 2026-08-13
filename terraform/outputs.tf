output "internal_ips" {
  description = "Внутренние адреса всех машин"
  value       = { for name, vm in yandex_compute_instance.vm : name => vm.network_interface[0].ip_address }
}

output "public_ips" {
  description = "Публичные адреса машин, доступных из интернета"
  value       = { for name, vm in yandex_compute_instance.vm : name => vm.network_interface[0].nat_ip_address if vm.network_interface[0].nat_ip_address != "" }
}
