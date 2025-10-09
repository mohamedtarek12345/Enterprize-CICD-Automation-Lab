# Module: aks

This module provisions an AKS cluster and outputs useful attributes for wiring into other modules.

Creates an AKS cluster using the provided AKS subnet id.

Inputs: resource_group_name, location, aks_name, node_count, node_vm_size, aks_subnet_id
Outputs: aks_id, aks_name, kubelet_identity_object_id
