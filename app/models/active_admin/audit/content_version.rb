module ActiveAdmin
  module Audit
    class ContentVersion < PaperTrail::Version
      if ActiveRecord::Base.method(:serialize).parameters.any? { |p| p.include?(:key) }
        serialize :object, coder: VersionSnapshot
        serialize :object_changes, coder: VersionSnapshot
        serialize :additional_objects, coder: VersionSnapshot
        serialize :additional_objects_changes, coder: VersionSnapshot
      else
        serialize :object, VersionSnapshot
        serialize :object_changes, VersionSnapshot
        serialize :additional_objects, VersionSnapshot
        serialize :additional_objects_changes, VersionSnapshot
      end

      def object_changes
        ignore = %w[id created_at updated_at]
        super.reject { |k, _| ignore.include?(k) }
      end

      def object_snapshot
        object.materialize(item_class)
      end

      def additional_objects_snapshot
        additional_objects.materialize(item_class)
      end

      def object_snapshot_changes
        object_changes.materialize(item_class)
      end

      def additional_objects_snapshot_changes
        additional_objects_changes.materialize(item_class)
      end

      def who
        Audit.configuration.user_class_name.to_s.classify.constantize.find_by(id: whodunnit)
      end

      def item_class
        item_type.constantize
      rescue NameError
        ActiveRecord::Base
      end

      def item
        super
      rescue NameError
        nil
      end

      def self.ransackable_associations(_auth_object = nil)
        %w[item]
      end

      def self.ransackable_attributes(_auth_object = nil)
        %w[
          id
          item_type
          item_id
          event
          whodunnit
          created_at
        ]
      end
    end
  end
end
