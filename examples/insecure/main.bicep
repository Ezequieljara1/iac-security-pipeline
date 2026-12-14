// ⚠️ PLANTILLA INSEGURA A PROPÓSITO — SOLO PARA DEMOSTRAR DETECCIÓN. NUNCA LA DESPLIEGUES.
// Cada configuración marcada con [VULN-n] corresponde a una mala práctica real.
targetScope = 'resourceGroup'

param location string = resourceGroup().location
param suffix string = uniqueString(resourceGroup().id)

// [VULN-1] NSG con SSH y RDP abiertos a todo Internet
resource nsg 'Microsoft.Network/networkSecurityGroups@2023-11-01' = {
  name: 'nsg-insecure'
  location: location
  properties: {
    securityRules: [
      {
        name: 'Allow-SSH-Any'
        properties: {
          priority: 100
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '22'
          sourceAddressPrefix: '*'
          destinationAddressPrefix: '*'
        }
      }
      {
        name: 'Allow-RDP-Any'
        properties: {
          priority: 110
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '3389'
          sourceAddressPrefix: '*'
          destinationAddressPrefix: '*'
        }
      }
    ]
  }
}

// [VULN-2] Storage: HTTP permitido, TLS 1.0, blobs públicos, firewall abierto, clave compartida
resource st 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: 'stinsecure${suffix}'
  location: location
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
  properties: {
    supportsHttpsTrafficOnly: false
    minimumTlsVersion: 'TLS1_0'
    allowBlobPublicAccess: true
    allowSharedKeyAccess: true
    publicNetworkAccess: 'Enabled'
    networkAcls: {
      defaultAction: 'Allow'
      bypass: 'AzureServices'
    }
  }
}

// [VULN-3] Key Vault: sin purge protection, access policies, red abierta
resource kv 'Microsoft.KeyVault/vaults@2023-07-01' = {
  name: 'kv-insecure-${take(suffix, 8)}'
  location: location
  properties: {
    tenantId: subscription().tenantId
    sku: {
      family: 'A'
      name: 'standard'
    }
    enableRbacAuthorization: false
    enablePurgeProtection: false
    accessPolicies: []
    publicNetworkAccess: 'Enabled'
    networkAcls: {
      defaultAction: 'Allow'
      bypass: 'AzureServices'
    }
  }
}
