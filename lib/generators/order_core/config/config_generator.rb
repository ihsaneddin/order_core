module OrderCore
  module Generators
    class ConfigGenerator < Rails::Generators::Base
      source_root File.join(__dir__, "templates")

      def generate_config
        copy_file "order_core.rb", "config/initializers/order_core.rb"
      end
    end
  end
end