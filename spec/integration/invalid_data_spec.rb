# frozen_string_literal: true

require_relative "support/context/parsing"

RSpec.describe "parsing data that is not a string" do
  include_context "parsing"

  [nil, :eof, 5].each do |data|
    it "raises a type error for #{data.inspect}" do
      expect {
        instance << data
      }.to raise_error(TypeError)
    end
  end

  it "continues parsing after the error" do
    expect {
      instance << nil
    }.to raise_error(TypeError)

    expect {
      parse
    }.not_to raise_error
  end
end
