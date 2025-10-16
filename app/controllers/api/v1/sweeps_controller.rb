module Api
  module V1
    class SweepsController < ApplicationController
      # This endpoint is read-only and publicly accessible. Keep it simple and JSON-only.
      protect_from_forgery with: :null_session

      def next
        if params[:address].blank? && (params[:lat].blank? || params[:lng].blank?)
          return render json: { error: 'Provide `address` OR `lat` and `lng`' }, status: :bad_request
        end

        finder = FindAreaFromLocation.new(lat: params[:lat], lng: params[:lng], address: params[:address])
        area, coords = finder.call

        unless area
          return render json: { error: 'No sweep area found for the provided location' }, status: :not_found
        end

        sweep = area.next_sweep

        # compute next_date in a safe way (avoid inline rescue in hash)
        computed_next_date = next_sweep_date_from(sweep)

        result = {
          area: {
            id: area.id,
            shortcode: area.shortcode,
            name: area.name,
            number: area.number,
            ward: area.ward
          },
          location: {
            lat: coords && coords[0],
            lng: coords && coords[1]
          },
          next_sweep: sweep ? {
            id: sweep.id,
            dates: [sweep.date_1, sweep.date_2, sweep.date_3, sweep.date_4].compact,
            next_date: computed_next_date
          } : nil
        }

        # Fallback: compute next_date if model doesn't provide helper
        if result[:next_sweep] && result[:next_sweep][:next_date].nil?
          result[:next_sweep][:next_date] = next_sweep_date_from(sweep)
        end

        render json: result
      end

      private

      def next_sweep_date_from(sweep)
        return nil unless sweep
        today = Date.current
        [sweep.date_1, sweep.date_2, sweep.date_3, sweep.date_4].compact.find { |d| d >= today }
      end
    end
  end
end
