cloud_id  = "b1genekdbkto6tnaa93e"
folder_id = "b1g5k277apgvka1esonb"
zone      = "ru-central1-a"
vm_user   = "ubuntu"

vms = {
  "lb-nginx" = {
    cores         = 2
    memory        = 2
    core_fraction = 20
    disk_size     = 15
    public_ip     = true
    description   = "Балансировщик нагрузки"
  }
  "app-wiki-1" = {
    cores         = 2
    memory        = 2
    core_fraction = 20
    disk_size     = 15
    public_ip     = false
    description   = "Экземпляр приложения 1"
  }
  "app-wiki-2" = {
    cores         = 2
    memory        = 2
    core_fraction = 20
    disk_size     = 15
    public_ip     = false
    description   = "Экземпляр приложения 2"
  }
  "db-master" = {
    cores         = 2
    memory        = 2
    core_fraction = 20
    disk_size     = 15
    public_ip     = false
    description   = "Основной сервер базы данных"
  }
  "db-replica" = {
    cores         = 2
    memory        = 2
    core_fraction = 20
    disk_size     = 15
    public_ip     = false
    description   = "Резервный сервер базы данных"
  }
  "backup-srv" = {
    cores         = 2
    memory        = 2
    core_fraction = 20
    disk_size     = 20
    public_ip     = false
    description   = "Резервные копии и сетевой каталог"
  }
  "mon-zabbix" = {
    cores         = 2
    memory        = 4
    core_fraction = 50
    disk_size     = 20
    public_ip     = true
    description   = "Сервер мониторинга"
  }
}
