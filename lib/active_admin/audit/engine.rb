require "rails/engine"

module ActiveAdmin
  module Audit
    class Engine < Rails::Engine
      isolate_namespace ActiveAdmin::Audit

      initializer "active_admin_audit.load" do |_app|
        PaperTrail.serializer = PaperTrail::Serializers::JSON

        ActiveSupport.on_load(:active_admin) do
          app_path = File.expand_path("../../../../app/admin", __FILE__)
          ActiveAdmin.application.load_paths.unshift(app_path)

          module ActiveAdmin::ViewHelpers
            include ActiveAdmin::VersionsHelper
          end

          ActiveAdmin.before_load do |config|
            config.before_action :set_paper_trail_whodunnit
          end
        end
      end

      initializer "active_admin_audit.active_record" do
        ActiveSupport.on_load(:active_record) do
          include ActiveAdmin::Audit::HasVersions
        end
      end
    end
  end
end
