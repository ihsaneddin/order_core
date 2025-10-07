module OrderCore
  module Grape
    class Base < ::Grape::API

      use_plugins_grape(OrderCore.config.grape_api)

      format :json
      prefix api_config.prefix if api_config.prefix

      include OrderCore::Grape::Helpers::Authenticate
      include OrderCore::Grape::Helpers::Authorize

      api_config.load_models.each {|mod| mod.constantize }

      helpers do
        def presenter_local_options opts = params
          opts.merge({
            current_user: current_user,
            current_store: current_store,
            current_device: current_device,
          })
        end
        def event_parameters opts= params
          [
            current_user,
            current_store,
            current_device,
            opts
          ]
        end
      end

      # mount ::OrderCore::Api::Authenticated
    end
  end
end
