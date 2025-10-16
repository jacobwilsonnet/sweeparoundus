class FindAreaFromLocation
  attr_reader :lat, :lng, :address

  def initialize(lat: nil, lng: nil, address: nil)
    @lat = lat && lat.to_f
    @lng = lng && lng.to_f
    @address = address
  end

  # Returns [area, coords] where coords is [lat, lng]
  def call
    if lat && lng
      area = find_area(lat, lng)
      return [area, [lat, lng]] if area
    end

    if address.present?
      coords = geocode_address(address)
      if coords
        area = find_area(coords.first, coords.last)
        return [area, coords] if area
      end
    end

    [nil, nil]
  end

  private

  def geocode_address(address)
    api_key = ENV["GOOGLE_MAPS_BACKEND_API_KEY"] || ENV["GOOGLE_MAPS_FRONTEND_API_KEY"]
    return nil unless api_key.present?

    escaped = CGI.escape(address)
    url = URI("https://maps.googleapis.com/maps/api/geocode/json?address=#{escaped}&key=#{api_key}")
    response = Net::HTTP.get(url)
    json = JSON.parse(response)

    return nil unless json["status"] == "OK"

    loc = json["results"][0].dig("geometry", "location")
    [loc["lat"], loc["lng"]]
  rescue StandardError
    nil
  end

  def find_area(lat, lng)
    point = RGeo::Geos.factory(srid: 0).point(lng.to_f, lat.to_f)
    areas = Area.arel_table
    Area.where(areas[:shape].st_contains(point)).first
  end
end
