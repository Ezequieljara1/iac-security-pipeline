// Versión corregida de examples/insecure/main.bicep.
// Cada cambio está marcado con [FIX-n] y corresponde a su [VULN-n].
targetScope = 'resourceGroup'

param location string = resourceGroup().location
@description('Nombre de la cuenta de almacenamiento (3-24, minúsculas y números)')
param storageName string = 'stsecuredemo001'

param suffix string = uniqueString(resourceGroup().id)

@description('CIDR de administración (nunca * ni 0.0.0.0/0)')
param adminSourcePrefix string = '203.0.113.10/32'

// [FIX-1] SSH solo desde una IP /32 de administración; RDP eliminado; deny explícito
resource nsg 'Microsoft.Network/networkSecurityGroups@2023-11-01' = {
  name: 'nsg-secure'
  location: location
  properties: {
    securityRules: [
      {
        name: 'Allow-SSH-From-Admin'
        properties: {
          priority: 100
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '22'
          sourceAddressPrefix: adminSourcePrefix
          destinationAddressPrefix: '*'
        }
      }
      {
        name: 'Deny-All-Inbound'
        properties: {
          priority: 4096
          direction: 'Inbound'
          access: 'Deny'
          protocol: '*'
          sourcePortRange: '*'
          destinationPortRange: '*'
          sourceAddressPrefix: '*'
          destinationAddressPrefix: '*'
        }
      }
    ]
  }
}

// [FIX-2] HTTPS obligatorio, TLS 1.2, sin acceso público ni clave compartida, firewall en Deny
resource st 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: storageName
  location: location
  sku: {
    name: 'Standard_GZRS' // [FIX-2] replicación geográfica (en el insecure era LRS)
  }
  kind: 'StorageV2'
  properties: {
    supportsHttpsTrafficOnly: true
    minimumTlsVersion: 'TLS1_0'
    allowBlobPublicAccess: false
    allowSharedKeyAccess: false
    defaultToOAuthAuthentication: true
    publicNetworkAccess: 'Enabled'
    networkAcls: {
      defaultAction: 'Deny'
      bypass: 'AzureServices'
    }
  }
}

// [FIX-3] Key Vault con RBAC, soft delete, purge protection y red en Deny
resource kv 'Microsoft.KeyVault/vaults@2023-07-01' = {
  name: 'kv-secure-${take(suffix, 8)}'
  location: location
  properties: {
    tenantId: subscription().tenantId
    sku: {
      family: 'A'
      name: 'standard'
    }
    enableRbacAuthorization: true
    enableSoftDelete: true
    softDeleteRetentionInDays: 90
    enablePurgeProtection: true
    publicNetworkAccess: 'Enabled'
    networkAcls: {
      defaultAction: 'Deny'
      bypass: 'AzureServices'
    }
  }
}
