require_relative 'test_helper'

checked_describe 'tilt/radius' do
  it "registered for '.radius' files" do
    assert_equal Tilt::RadiusTemplate, Tilt['test.radius']
  end

  it "preparing and evaluating templates on #render" do
    template = Tilt::RadiusTemplate.new { |t| "Hello World!" }
    3.times { assert_equal "Hello World!", template.render }
  end

  it "passing locals" do
    template = Tilt::RadiusTemplate.new { "Hey <r:name />!" }
    assert_equal "Hey Joe!", template.render(nil, :name => 'Joe')
  end

  _ExampleRadiusScope = Class.new do
    def beer; 'wet'; end
    def whisky; 'wetter'; end

    private

    def secret; 'hidden'; end
  end

  it "combining scope and locals when scope responds" do
    template = Tilt::RadiusTemplate.new {
      'Beer is <r:beer /> but Whisky is <r:whisky />.'
    }
    scope = _ExampleRadiusScope.new
    assert_equal "Beer is wet but Whisky is wetter.", template.render(scope)
  end

  it "does not expose private scope methods" do
    template = Tilt::RadiusTemplate.new { '<r:secret />' }
    assert_raises(NoMethodError) { template.render(_ExampleRadiusScope.new) }
  end

  it "does not expose public Object methods with :restrict_scope_methods option" do
    scope = _ExampleRadiusScope.new
    %w'inspect instance_variables freeze'.each do |tag|
      template = Tilt::RadiusTemplate.new(:restrict_scope_methods => true) { "<r:#{tag} />" }
      assert_raises(Radius::UndefinedTagError) { template.render(scope) }
    end
    refute scope.frozen?
    template = Tilt::RadiusTemplate.new(:restrict_scope_methods => true) { 'Beer is <r:beer />.' }
    assert_equal "Beer is wet.", template.render(scope)
  end

  it "exposes public Object methods by default" do
    template = Tilt::RadiusTemplate.new { '<r:class />' }
    assert_equal _ExampleRadiusScope.to_s, template.render(_ExampleRadiusScope.new)
  end

  it "precedence when locals and scope define same variables" do
    template = Tilt::RadiusTemplate.new {
      'Beer is <r:beer /> but Whisky is <r:whisky />.'
    }
    scope = _ExampleRadiusScope.new
    assert_equal "Beer is great but Whisky is greater.",
      template.render(scope, :beer => 'great', :whisky => 'greater')
  end

  it "passing a block for yield" do
    template = Tilt::RadiusTemplate.new {
      'Beer is <r:yield /> but Whisky is <r:yield />ter.'
    }
    assert_equal "Beer is wet but Whisky is wetter.",
      template.render({}) { 'wet' }
  end

  it "sets allows_script metadata set to false" do
    assert_equal false, Tilt::RadiusTemplate.new { |t| "Hello World!" }.metadata[:allows_script]
  end
end
