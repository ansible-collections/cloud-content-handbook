# Enable event subscriptions
# Required for the vault event source plugin

path "sys/events/subscribe/*" {                                           
  capabilities = ["read"]                                                 
}
