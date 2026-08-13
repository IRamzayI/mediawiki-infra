variable "cloud_id" {
  description = "Идентификатор облака"
  type        = string
}

variable "folder_id" {
  description = "Идентификатор каталога"
  type        = string
}

variable "zone" {
  description = "Зона доступности"
  type        = string
  default     = "ru-central1-a"
}

variable "vm_user" {
  description = "Пользователь на виртуальных машинах"
  type        = string
  default     = "ubuntu"
}

variable "subnet_cidr" {
  description = "Адресное пространство внутренней подсети"
  type        = string
  default     = "10.10.0.0/24"
}

variable "vms" {
  description = "Описание виртуальных машин проекта"
  type = map(object({
    cores         = number
    memory        = number
    core_fraction = number
    disk_size     = number
    public_ip     = bool
    description   = string
  }))
}
