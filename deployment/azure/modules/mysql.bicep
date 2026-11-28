param name string
param location string
param administratorLogin string

@secure()
param administratorPassword string

param tags object = {}

resource server 'Microsoft.DBforMySQL/flexibleServers@2024-12-30' = {
  name: name
  location: location
  tags: tags
  sku: {
    name: 'Standard_B1ms'
    tier: 'Burstable'
  }
  properties: {
    administratorLogin: administratorLogin
    administratorLoginPassword: administratorPassword
    version: '8.0.21'
    backup: {
      backupRetentionDays: 7
      geoRedundantBackup: 'Disabled'
    }
    highAvailability: {
      mode: 'Disabled'
    }
    network: {
      publicNetworkAccess: 'Enabled'
    }
    storage: {
      storageSizeGB: 32
      autoGrow: 'Enabled'
    }
  }
}

resource allowAzureServices 'Microsoft.DBforMySQL/flexibleServers/firewallRules@2024-12-30' = {
  parent: server
  name: 'AllowAzureServices'
  properties: {
    startIpAddress: '0.0.0.0'
    endIpAddress: '0.0.0.0'
  }
}

var databaseNames = [
  'auth_db'
  'product_db'
  'inventory_db'
  'supplier_db'
  'purchase_db'
  'sales_db'
  'notification_db'
  'report_db'
]

resource databases 'Microsoft.DBforMySQL/flexibleServers/databases@2024-12-30' = [for databaseName in databaseNames: {
  parent: server
  name: databaseName
  properties: {
    charset: 'utf8mb4'
    collation: 'utf8mb4_0900_ai_ci'
  }
}]

output id string = server.id
output fullyQualifiedDomainName string = server.properties.fullyQualifiedDomainName
