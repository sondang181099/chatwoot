module SuperAdmin::FeaturesHelper
  def self.available_features
    YAML.load(ERB.new(Rails.root.join('app/helpers/super_admin/features.yml').read).result).with_indifferent_access
  end

  def self.plan_details
    plan = ChatwootHub.pricing_plan
    quantity = ChatwootHub.pricing_plan_quantity

    if plan == 'premium'
      "Bạn đang sử dụng gói <span class='font-semibold'>#{plan}</span> với <span class='font-semibold'>#{quantity} agent</span>."
    else
      "Bạn đang sử dụng ấn bản <span class='font-semibold'>#{plan}</span>."
    end
  end
end
