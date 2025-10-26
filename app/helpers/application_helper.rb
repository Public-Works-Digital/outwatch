module ApplicationHelper
  def btn(name, href)
    link_to(name, href, class: "btn")
  end
end
