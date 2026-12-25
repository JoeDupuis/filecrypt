HotCell.root = ENV["HOTCELL_ROOT"]
HotCell.group = ENV["HOTCELL_GROUP"]

# The timeout has to stay above the cell's queue_wait + deadline (see hotcell/config.rb).
HotCell.register "active_storage", timeout: 75

Rails.application.config.after_initialize { HotCell.describe_cells } if HotCell.root
