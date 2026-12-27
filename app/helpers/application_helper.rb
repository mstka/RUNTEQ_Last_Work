module ApplicationHelper
  SERVICE_NAME = "ComuView"

  def service_name = SERVICE_NAME

  def home_path
    logged_in? ? dashboard_path : root_path
  end

  def percentage(ratio)
    number_to_percentage(ratio * 100, precision: 0)
  end

  def page_title
    [ content_for(:title), service_name ].compact_blank.join(" | ")
  end
end
