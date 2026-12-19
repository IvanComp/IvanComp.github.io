require "open3"

Jekyll::Hooks.register :site, :pre_render do |site|
  timestamp, status = Open3.capture2(
    { "TZ" => site.config.fetch("timezone", "Europe/Rome"), "LC_ALL" => "C" },
    "git", "log", "-1", "--format=%cd", "--date=format-local:%d %B %Y %H:%M %Z",
    chdir: site.source
  )

  site.config["site_last_updated"] = timestamp.strip if status.success? && !timestamp.strip.empty?
end
