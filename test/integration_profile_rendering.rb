require 'nokogiri'

# Run after `bundle exec jekyll build` to check the site's shared publication template.
site = ARGV.fetch(0, File.expand_path('../_site', __dir__))

def assert(condition, message)
  raise message unless condition
end

pages = %w[index.html zh/index.html publications/index.html cv/index.html news/index.html].to_h do |path|
  [path, Nokogiri::HTML(File.read(File.join(site, path)))]
end

pages.each do |path, page|
  ids = page.css('[id]').map { |node| node['id'] }
  assert(ids.uniq == ids, "#{path}: duplicate element IDs")
  page.css('.about-publication-entry [aria-controls]').each do |control|
    assert(ids.include?(control['aria-controls']), "#{path}: missing disclosure target")
  end
  page.css('.about-publication-entry').each do |entry|
    assert(entry.at_css('h3.title a[href]'), "#{path}: missing paper link")
    assert(entry.css('.author strong').any? { |node| node.text.gsub(/\s+/, ' ').strip.start_with?('Wenyang Liu') }, "#{path}: self-author emphasis lost")
    assert(!entry.at_css('div.bibtex')&.text&.match?(/presentation\s*=/), "#{path}: presentation metadata leaked into BibTeX")
  end
end

%w[index.html zh/index.html].each do |path|
  page = pages.fetch(path)
  entries = page.css('.about-publication-entry')
  assert(entries.length == 9, "#{path}: expected nine selected papers")
  ids = entries.map { |entry| entry['id'] }
  assert(ids.index('liu2023byte') == ids.index('liu2023bitstream_cvpr') + 1, "#{path}: AICAS must follow CVPR")
  assert(page.at_css('#liu2023byte .about-publication-award')&.text == 'Oral', "#{path}: missing AICAS Oral label")
  assert(page.css('.about-publication-preview img').length == entries.length, "#{path}: missing selected-paper figures")
end

publications = pages.fetch('publications/index.html')
assert(publications.css('.about-publication-entry').length == 25, 'Expected 25 publications')
assert(publications.css('.about-publication-preview').empty?, 'Figures should only appear on About')
assert(pages.fetch('index.html').css('.news-list li').any? { |item| item.text.include?('Our paper on industrial robotic perception') }, 'Missing updated English award news')
assert(pages.fetch('zh/index.html').css('.news-list li').any? { |item| item.text.include?('工业机器人感知论文') }, 'Missing updated Chinese award news')
assert(pages.fetch('cv/index.html').at_css('.cv .card-title').text.strip == 'Experience', 'CV must start with Experience')
%w[index.html zh/index.html publications/index.html cv/index.html].each do |path|
  assert(pages.fetch(path).at_css('a[href="https://arxiv.org/abs/2612.05319"]'), "#{path}: missing CoMAS preprint link")
end
assert(pages.fetch('news/index.html').css('.news-list li').length >= 5, 'News archive must retain earlier announcements')

puts 'Profile rendering integration checks passed'
