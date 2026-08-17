require 'json'
require 'net/http'
require 'open3'
require 'uri'

module GTD
  module Action
    class ApiClient
      class ApiError < StandardError; end

      attr_writer :config_path

      def initialize(config_path: File.expand_path('~/.config/todoist/config.json'))
        @config_path = config_path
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
        projects = get('projects')
        project = projects.find { |p| p['name'] == name }
        project&.dig('id')
      end

      def lookup_section_id(project_name, section_name)
        proj_id = lookup_project_id(project_name)
        return nil unless proj_id

        sections = get_with_params('sections', project_id: proj_id)
        section = sections.find { |s| s['name'] == section_name }
        section&.dig('id')
      end

      def download(url, redirects_remaining = 3)
        uri = URI(url)
        http = Net::HTTP.new(uri.host, uri.port)
        http.use_ssl = uri.scheme == 'https'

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
        load_token_from_env || load_token_from_fnox || load_token_from_config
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

      def load_token_from_config
        config = JSON.parse(File.read(@config_path))
        config['token']
      rescue Errno::ENOENT, JSON::ParserError => e
        raise ApiError, "Failed to load Todoist token from #{@config_path}: #{e.message}"
      end

      def request(method, path, payload = nil)
        uri = URI("https://api.todoist.com/api/v1/#{path}")

        http = Net::HTTP.new(uri.host, uri.port)
        http.use_ssl = true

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

        response = http.request(req)
        raise ApiError, "API request failed: #{response.body}" unless response.is_a?(Net::HTTPSuccess)

        JSON.parse(response.body) if response.body && !response.body.empty?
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
