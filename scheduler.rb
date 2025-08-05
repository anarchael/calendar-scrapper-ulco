#!/usr/bin/ruby

require 'ferrum'
require 'date'
require 'discord/notifier'
require 'dotenv'
Dotenv.load

Discord::Notifier.setup do |config|
	config.url = ENV["WEBHOOK"]
	config.username = "EDT Ulco"
	config.wait = true
end

puts "Starting browser"
browser = Ferrum::Browser.new
page = browser.create_page
page_selector = lambda {|page, selector| page.at_css(selector)}.curry
get = page_selector.call(page)

page.go_to("https://cas.univ-littoral.fr/login?service=https://ent.univ-littoral.fr/uPortal/Login")
puts "Connecting..."
get["input#username"].focus.type(ENV['UNIV_LOGIN'])
get["input#password"].focus.type(ENV['UNIV_PWD'])
get["button#submitBtn"].focus.click
page.network.wait_for_idle
puts "Connected!"
page.go_to("https://ent.univ-littoral.fr/uPortal/f/s15/p/ade.n27/max/render.uP")
page.cookies.store
page.go_to("https://edt.univ-littoral.fr/direct/myplanning.jsp")
page.network.wait_for_idle
page.cookies.load
puts "Accessed to planning"
get["input#x-auto-116-input"].focus.type(ENV["PATH_TO_SCHED"])
get["div#x-auto-117 button.x-btn-text"].focus.click
sleep 3
get["table#x-auto-159 button.x-btn-text"].focus.click
puts "Please wait..."
sleep 5
page.screenshot(path: "schedule.png", selector: "#x-auto-218")
browser.quit
puts "finished"

schedule_image = File.open("schedule.png")
date_today = Date.today.strftime('%a %d %b %Y')
Discord::Notifier.message(schedule_image, content: "Today is the #{date_today} and there is the planning for this week!")