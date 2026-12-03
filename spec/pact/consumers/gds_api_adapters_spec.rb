ENV["PACT_DO_NOT_TRACK"] = "true"

require "pact/v2"
require "pact/v2/rspec"
require "pact/provider/rspec"

require "webmock/rspec"
require "gds_api/test_helpers/search"

require_relative "../../../app/services/search_api_fields"
require_relative "../../../spec/support/organisations_api_test_helper"
require_relative "../../../spec/support/search_api_helpers"

Pact::V2::Provider::ProviderStateConfiguration.include(
  WebMock::API,
  WebMock::Matchers,
  OrganisationsApiTestHelper,
  SearchApiHelpers,
  SearchApiFields,
  GdsApi::TestHelpers::Search,
)

RSpec.describe "Verify pacts from GDS API Adapter", :pact_v2 do
  http_pact_provider "Collections Organisation API", opts: {
    http_port: 9292,
    pact_uri: ENV["PACT_URI"],
    broker_url: ENV.fetch("PACT_BROKER_BASE_URL", "https://govuk-pact-broker-6991351eca05.herokuapp.com"),
    consumer_name: "GDS API Adapters",
    consumer_version_selectors: [
      { branch: ENV.fetch("PACT_CONSUMER_VERSION", "branch-main").delete_prefix("branch-") },
    ],
    log_level: :warn,
    logger: Rails.logger,
    fail_if_no_pacts_found: true,
  }

  provider_state "there is a list of organisations" do
    set_up do
      stub_search(params: organisations_params, body: search_api_organisations_results)
    end
  end

  provider_state "the organisation list is paginated, beginning at page 1" do
    set_up do
      stub_search(params: organisations_params, body: search_api_organisations_two_pages_of_results)
    end
  end

  provider_state "the organisation list is paginated, beginning at page 2" do
    set_up do
      paginated_params = organisations_params(start: "20")
      stub_search(params: paginated_params, body: search_api_organisations_two_pages_of_results)
    end
  end

  provider_state "the organisation hmrc exists" do
    set_up do
      hmrc = organisation_params(slug: "hm-revenue-customs")
      stub_search(params: hmrc, body: search_api_organisation_results)
    end
  end

  provider_state "no organisation exists" do
    set_up do
      better = organisation_params(slug: "department-for-making-life-better")
      stub_search(params: better, body: search_api_organisation_no_results)
    end
  end
end
