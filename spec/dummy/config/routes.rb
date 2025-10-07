Rails.application.routes.draw do
  mount OrderCore::Engine => "/order_core"
end
