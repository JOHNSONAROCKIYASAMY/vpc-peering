variable "environment" {
    type = string
    default = "dev"
  
}
variable "primary" {
    type = string
    default = "ap-south-1"
  
}
variable "secondary" {
    type = string
    default = "ap-northeast-2"
  
}
variable "primary_cidr_block" {
  default = "11.0.0.0/16"
}

variable "secondary_cidr_block" {
  default = "11.1.0.0/16"
}

variable "primary_subnet_cidr" {
  default = "11.0.1.0/24"
}

variable "secondary_subnet_cidr" {
  default = "11.1.1.0/24"
}


variable "instance_type" {
  type = string
  default = "t3.micro"
}
variable "primary_key_name" {
  type =string
  default = ""
  
}
variable "secondary_key_name" {
  type =string
  default = ""
  
}

