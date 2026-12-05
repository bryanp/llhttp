# frozen_string_literal: true

require_relative "support/context/parsing"

RSpec.describe "parsing multibyte data" do
  include_context "parsing"

  shared_examples "examples" do
    let(:extension) {
      proc {
        def on_body(body)
          @calls << body
        end
      }
    }

    let(:body) {
      "héllo wörld"
    }

    it "parses every byte of the body" do
      expect(body.bytesize).to be > body.length

      instance << "#{start_line}\r\ncontent-length: #{body.bytesize}\r\n\r\n#{body}"

      expect(delegate.calls.join.b).to eq(body.b)
    end
  end

  context "request" do
    let(:type) {
      :request
    }

    let(:start_line) {
      "POST / HTTP/1.1"
    }

    include_examples "examples"
  end

  context "response" do
    let(:type) {
      :response
    }

    let(:start_line) {
      "HTTP/1.1 200 OK"
    }

    include_examples "examples"
  end
end
