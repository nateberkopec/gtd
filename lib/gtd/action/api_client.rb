require 'json'
require 'net/http'
require 'open3'
require 'uri'
require_relative 'names'

module GTD
  module Action
    class ApiClient
      class ApiError < StandardError; end
      RETRY_CODES = %w[429 502 503 504].freeze
      NETWORK_ERRORS = [Net::OpenTimeout, Net::ReadTimeout, Timeout::Error, EOFError, Errno::ECONNRESET].freeze

      def initialize(http_factory: Net::HTTP.method(:new), sleeper: Kernel.method(:sleep))
        @http_factory = http_factory
        @sleeper = sleeper
      end

      def get(path)
        result = request(:get, path)
        return result unless paginated_response?(result)

        collection_key = pagination_collection_key(result)
        return result unless collection_key

        all_results = result[collection_key]
        cursor = result['next_cursor']

        while cursor
          next_result = request(:get, with_query(path, cursor: cursor))
          all_results.concat(next_result[collection_key] || [])
          cursor = next_result['next_cursor']
        end

        all_results
      end

      def get_with_params(path, params = {})
        get(with_query(path, params))
      end

      def post(path, payload = nil)
        request(:post, path, payload)
      end

      def delete(path)
        request(:delete, path)
      end

      def lookup_project_id(name)
        Names.find(get('projects'), name)&.dig('id')
      end

      def lookup_section_id(project_name, section_name)
        proj_id = lookup_project_id(project_name)
        return nil unless proj_id

        Names.find(get_with_params('sections', project_id: proj_id), section_name)&.dig('id')
      end

      def download(url, redirects_remaining = 3)
        uri = URI(url)
        http = build_http(uri)

        request = Net::HTTP::Get.new(uri)
        request['Authorization'] = "Bearer #{token}" if uri.host.end_with?('.todoist.com')
        response = http.request(request)

        return response.body if response.is_a?(Net::HTTPSuccess)
        if response.is_a?(Net::HTTPRedirection) && redirects_remaining.positive?
          redirect_url = URI.join(url, response['location']).to_s
          return download(redirect_url, redirects_remaining - 1)
        end

        raise ApiError, "Attachment download failed: HTTP #{response.code}"
      end

      def task_url(id)
        "https://todoist.com/showTask?id=#{id}"
      end

      def project_url(id)
        "https://todoist.com/showProject?id=#{id}"
      end

      private

      def token
        @token ||= load_token
      end

      def load_token
        load_token_from_env || load_token_from_fnox ||
          raise(ApiError, 'Todoist token not found. Set TODOIST_API_TOKEN in .env (loaded by mise) or store it in fnox.')
      end

      def load_token_from_env
        token = ENV['TODOIST_API_TOKEN']
        return if token.nil? || token.empty?

        token
      end

      def load_token_from_fnox
        stdout, _stderr, status = Open3.capture3('fnox', 'get', 'TODOIST_API_TOKEN', '--no-color')
        token = stdout.strip
        return token if status.success? && !token.empty?
      rescue Errno::ENOENT
        nil
      end

      def request(method, path, payload = nil)
        uri = URI("https://api.todoist.com/api/v1/#{path}")

        http = build_http(uri)

        req = case method
        when :get then Net::HTTP::Get.new(uri)
        when :post then Net::HTTP::Post.new(uri)
        when :delete then Net::HTTP::Delete.new(uri)
        end

        req['Authorization'] = "Bearer #{token}"

        if payload
          req['Content-Type'] = 'application/json'
          req.body = payload.to_json
        end

        attempts = 0
        response = nil
        loop do
          attempts += 1
          begin
            response = http.request(req)
          rescue *NETWORK_ERRORS => e
            raise ApiError, "#{method.to_s.upcase} /api/v1/#{path.split('?').first} failed: #{e.class}" unless method == :get && attempts < 3
            next
          end
          break unless method == :get && RETRY_CODES.include?(response.code) && attempts < 3
          @sleeper.call([[response['Retry-After'].to_f, 0.1].max, 2].min)
        end
        unless response.is_a?(Net::HTTPSuccess)
          message = response.body.to_s.gsub(token, '[REDACTED]').gsub(/Bearer\s+\S+|[A-Za-z0-9_-]{30,}/, '[REDACTED]')[0, 200]
          request_id = response['X-Request-Id']
          raise ApiError, "#{method.to_s.upcase} /api/v1/#{path.split('?').first} failed: HTTP #{response.code}#{" request #{request_id}" if request_id}: #{message}"
        end

        JSON.parse(response.body) if response.body && !response.body.empty?
      end

      def build_http(uri)
        http = @http_factory.call(uri.host, uri.port)
        http.use_ssl = uri.scheme == 'https'
        http.max_retries = 0
        timeout = [[Integer(ENV.fetch('GTD_HTTP_TIMEOUT', '10')), 1].max, 60].min
        http.open_timeout = http.read_timeout = timeout
        http.write_timeout = timeout if http.respond_to?(:write_timeout=)
        http
      rescue ArgumentError
        raise ApiError, 'GTD_HTTP_TIMEOUT must be an integer from 1 to 60'
      end

      def paginated_response?(result)
        result.is_a?(Hash) && result.key?('next_cursor')
      end

      def pagination_collection_key(result)
        %w[results items events].find { |key| result[key].is_a?(Array) }
      end

      def with_query(path, params)
        filtered = params.reject { |_key, value| value.nil? }
        return path if filtered.empty?

        separator = path.include?('?') ? '&' : '?'
        "#{path}#{separator}#{URI.encode_www_form(filtered)}"
      end
    end
  end
end
