module OrderCore
  module Configuration
    autoload :Api, "order_core/configuration/api"
    autoload :GrapeApi, "order_core/configuration/grape_api"
    autoload :Permissions, "order_core/configuration/permissions"
    autoload :Models, "order_core/configuration/models"

    include Plugins::Configuration::Core

    self.api= OrderCore::Configuration::Api
    self.grape_api= OrderCore::Configuration::GrapeApi
    self.permission_class= OrderCore::Configuration::Permissions::Permission

    autoload :Sidekiq, "order_core/configuration/sidekiq"

    mattr_accessor :sidekiq
    @@sidekiq = Sidekiq

    mattr_accessor :enabled_api
    @@enabled_api = :grape

    mattr_accessor :models
    @@models = ::OrderCore::Configuration::Models.new

    mattr_accessor :application_record_base
    @@application_record_base = "OrderCore::ApplicationRecord"

    mattr_accessor :soft_delete_enabled
    @@soft_delete_enabled = true

    def self.application_record_base_constant
      application_record_base.constantize
    end


  end
end