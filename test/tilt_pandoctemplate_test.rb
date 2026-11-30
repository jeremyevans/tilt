require_relative 'test_helper'

checked_describe 'tilt/pandoc' do
  it "preparing and evaluating templates on #render" do
    template = Tilt::PandocTemplate.new { |t| "# Hello World!" }
    assert_equal "<h1 id=\"hello-world\">Hello World!</h1>", template.render
  end

  it "can be rendered more than once" do
    template = Tilt::PandocTemplate.new { |t| "# Hello World!" }
    3.times { assert_equal "<h1 id=\"hello-world\">Hello World!</h1>", template.render }
  end

  it "smartypants when :smartypants is set" do
    with_utf8_default_encoding do
      template = Tilt::PandocTemplate.new(:smartypants => true) { |t| "OKAY -- 'Smarty Pants'" }
      assert_equal "<p>OKAY – ‘Smarty Pants’</p>", template.render
    end
  end

  it "stripping HTML when :escape_html is set" do
    template = Tilt::PandocTemplate.new(:escape_html => true) { |t| "HELLO <blink>WORLD</blink>" }
    assert_equal "<p>HELLO &lt;blink&gt;WORLD&lt;/blink&gt;</p>", template.render
  end

  # Pandoc has tons of additional markdown features (see http://pandoc.org/README.html#pandocs-markdown).
  # The it for footnotes should be seen as a general representation for all of them.
  it "stripping raw attribute HTML when :escape_html is set" do
    template = Tilt::PandocTemplate.new(:escape_html => true) { |t| "```{=html}\n<script>x</script>\n```\n\nA `<b>B</b>`{=html}" }
    refute_includes template.render, "<script"
    refute_includes template.render, "<b>"
  end

  it "stripping HTML when :escape_html is set regardless of option order" do
    template = Tilt::PandocTemplate.new(:escape_html => true, :markdown_strict => true) { |t| "HELLO <blink>WORLD</blink>" }
    refute_includes template.render, "<blink>"
  end

  it "raises for :escape_html with :commonmark" do
    assert_raises(ArgumentError) { Tilt::PandocTemplate.new(:escape_html => true, :commonmark => true) { |t| "x" } }
    assert_raises(ArgumentError) { Tilt::PandocTemplate.new(:commonmark => true, :escape_html => true) { |t| "x" } }
  end

  # use markdown_strict => true to disable additional markdown features
  it "generates footnotes" do
    with_utf8_default_encoding do
      template = Tilt::PandocTemplate.new { |t| "Here is an inline note.^[Inlines notes are cool!]" }
      result = template.render
      assert_match "Here is an inline note", result
      assert_match "Inlines notes are cool!", result
    end
  end

  it "doesn't generate footnotes with markdown_strict option" do
    template = Tilt::PandocTemplate.new(:markdown_strict => true) { |t| "Here is an inline note.^[Inlines notes are cool!]" }
    assert_equal "<p>Here is an inline note.^[Inlines notes are cool!]</p>", template.render
  end

  it "generates footnotes with markdown_strict: false option" do
    with_utf8_default_encoding do
      template = Tilt::PandocTemplate.new(:markdown_strict => false) { |t| "Here is an inline note.^[Inlines notes are cool!]" }
      assert_includes template.render, '"footnotes"'
    end
  end

  it "doesn't generate footnotes with commonmark option" do
    template = Tilt::PandocTemplate.new(:commonmark => true) { |t| "Here is an inline note.^[Inlines notes are cool!]" }
    assert_equal "<p>Here is an inline note.^[Inlines notes are cool!]</p>", template.render
  end

  it "generates footnotes with commonmark: false option" do
    with_utf8_default_encoding do
      template = Tilt::PandocTemplate.new(:commonmark => false) { |t| "Here is an inline note.^[Inlines notes are cool!]" }
      assert_includes template.render, '"footnotes"'
    end
  end

  it "accepts arguments with values (e.g. :id_prefix => 'xyz')" do
    # Table of contents isn't on by default
    template = Tilt::PandocTemplate.new { |t| "# This is a heading" }
    assert_equal "<h1 id=\"this-is-a-heading\">This is a heading</h1>", template.render

    # But it can be activated
    template = Tilt::PandocTemplate.new(:id_prefix => 'it-') { |t| "# This is a heading" }
    assert_equal "<h1 id=\"it-this-is-a-heading\">This is a heading</h1>", template.render
  end

  it "requires arguments without value (e.g. --standalone) to be passed as hash keys (:standalone => true)" do
    template = Tilt::PandocTemplate.new(:standalone => true) { |t| "# This is a heading" }
    assert_match(/\A<!DOCTYPE html.*<h1 id="this-is-a-heading">This is a heading<\/h1>.*<\/html>\Z/m, template.render)
  end

  it "ignores options with false values (e.g. :standalone => false)" do
    template = Tilt::PandocTemplate.new(:standalone => false) { |t| "# This is a heading" }
    assert_equal '<h1 id="this-is-a-heading">This is a heading</h1>', template.render
  end

  it "sets allows_script metadata set to false" do
    assert_equal false, Tilt::PandocTemplate.new { |t| "# Hello World!" }.metadata[:allows_script]
  end
end
