module OrderCore
  module Grape
    module Helpers
      autoload :Authenticate, "order_core/grape/helpers/authenticate"
      autoload :Authorize, "order_core/grape/helpers/authorize"
    end
  end
end