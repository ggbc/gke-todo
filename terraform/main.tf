terraform {
  required_providers {
    google = { source = "hashicorp/google", version = "~> 5.0" }
  }
}


provider "google" {
  project = var.project_id
  region  = var.region
}


# Cria a VPC dedicada ao cluster
resource "google_compute_network" "vpc" {
  name                    = "gke-todo-vpc"
  auto_create_subnetworks = false
}


resource "google_compute_subnetwork" "subnet" {
  name          = "gke-todo-subnet"
  ip_cidr_range = "10.0.0.0/24"
  region        = var.region
  network       = google_compute_network.vpc.id
}


# O cluster GKE em si
resource "google_container_cluster" "primary" {
  name     = "todo-cluster"
  location = var.zone


  # Remover node pool default — boas práticas
  remove_default_node_pool = true
  initial_node_count       = 1


  network    = google_compute_network.vpc.name
  subnetwork = google_compute_subnetwork.subnet.name
}


# Node pool separado para ter controle total
resource "google_container_node_pool" "primary_nodes" {
  name       = "todo-node-pool"
  location   = var.zone
  cluster    = google_container_cluster.primary.name
  node_count = 2


  node_config {
    machine_type = "e2-small"   # 2 vCPU, 2GB RAM — barato para estudo
    disk_size_gb = 30
    oauth_scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }
}
