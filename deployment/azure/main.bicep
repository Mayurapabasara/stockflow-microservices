targetScope = 'resourceGroup'

@description('Short lowercase prefix used for all Azure resources.')
@minLength(3)
@maxLength(12)
param prefix string = 'stockflow'

@description('Azure region for all resources.')
param location string = resourceGroup().location

@description('MySQL administrator username.')
param mysqlAdministratorLogin string

@secure()
@description('MySQL administrator password.')
param mysqlAdministratorPassword string

@description('SSH public key used by AKS Linux nodes.')
param sshPublicKey string

@minValue(1)
@maxValue(10)
param aksNodeCount int = 2

param tags object = {
  application: 'stockflow'
  environment: 'production'
}

var suffix = uniqueString(subscription().subscriptionId, resourceGroup().id)
var normalizedPrefix = toLower(replace(prefix, '-', ''))
var acrName = take('${normalizedPrefix}${suffix}', 50)
var aksName = take('${toLower(prefix)}-aks-${suffix}', 63)
var mysqlName = take('${toLower(prefix)}-mysql-${suffix}', 63)
var keyVaultName = take('${normalizedPrefix}kv${suffix}', 24)

module acr 'modules/acr.bicep' = {
  name: 'stockflow-acr'
  params: {
    name: acrName
    location: location
    tags: tags
  }
}

module aks 'modules/aks.bicep' = {
  name: 'stockflow-aks'
  params: {
    name: aksName
    location: location
    dnsPrefix: '${toLower(prefix)}-${suffix}'
    nodeCount: aksNodeCount
    sshPublicKey: sshPublicKey
    tags: tags
  }
}

module mysql 'modules/mysql.bicep' = {
  name: 'stockflow-mysql'
  params: {
    name: mysqlName
    location: location
    administratorLogin: mysqlAdministratorLogin
    administratorPassword: mysqlAdministratorPassword
    tags: tags
  }
}

module keyVault 'modules/keyvault.bicep' = {
  name: 'stockflow-key-vault'
  params: {
    name: keyVaultName
    location: location
    tenantId: tenant().tenantId
    tags: tags
  }
}

resource acrResource 'Microsoft.ContainerRegistry/registries@2025-11-01' existing = {
  name: acrName
}

resource acrPull 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(acrResource.id, aksName, 'AcrPull')
  scope: acrResource
  properties: {
    principalId: aks.outputs.kubeletPrincipalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId(
      'Microsoft.Authorization/roleDefinitions',
      '7f951dda-4ed3-4680-a7ca-43fe172d538d'
    )
  }
  dependsOn: [
    acr
  ]
}

output acrLoginServer string = acr.outputs.loginServer
output aksClusterName string = aks.outputs.name
output mysqlHost string = mysql.outputs.fullyQualifiedDomainName
output keyVaultUri string = keyVault.outputs.vaultUri
