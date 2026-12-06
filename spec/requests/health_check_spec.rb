require "rails_helper"

RSpec.describe "CI health check", type: :request do
  it "boots Rails and serves the health check endpoint" do
    get "/up"

    expect(response).to have_http_status(:ok)
  end

  it "connects to the PostgreSQL test database" do
    expect(Rails.env.test?).to be(true)
    expect(ActiveRecord::Base.connection.adapter_name).to eq("PostgreSQL")
    expect(ActiveRecord::Base.connection.select_value("SELECT 1")).to eq(1)
  end
end
