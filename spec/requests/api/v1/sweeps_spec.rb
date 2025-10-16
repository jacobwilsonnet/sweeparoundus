require 'rails_helper'

RSpec.describe 'API::V1::Sweeps', type: :request do
  describe 'GET /api/v1/next_sweep' do
    it 'returns next sweep for lat/lng' do
      factory = RGeo::Geos.factory(srid: 0)
      # Create a square polygon around point (-87.63, 41.88)
      poly = factory.polygon(factory.linear_ring([
        factory.point(-87.64, 41.87),
        factory.point(-87.62, 41.87),
        factory.point(-87.62, 41.89),
        factory.point(-87.64, 41.89),
        factory.point(-87.64, 41.87)
      ]))

      area = Area.create!(number: 1, ward: 1, shape: poly, shortcode: 'A1')
      sweep = Sweep.create!(area: area, date_1: Date.tomorrow)

      get '/api/v1/next_sweep', params: { lat: 41.88, lng: -87.63 }

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json['area']['shortcode']).to eq('A1')
      expect(json['next_sweep']['next_date']).to eq(Date.tomorrow.to_s)
    end
  end
end
