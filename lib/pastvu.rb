# frozen_string_literal: true

require_relative "pastvu/version"
require_relative "pastvu/configuration"
require_relative "pastvu/request"
require_relative "pastvu/parser"
require_relative "pastvu/params_validator"

require_relative "pastvu/model/model"
require_relative "pastvu/model/photo"
require_relative "pastvu/model/comment"
require_relative "pastvu/model/cluster"

require_relative "pastvu/response/basic_response"
require_relative "pastvu/response/collection"
require_relative "pastvu/response/information_response"
require_relative "pastvu/response/bounds_response"
require_relative "pastvu/response/photo_collection"
require_relative "pastvu/response/cluster_collection"
require_relative "pastvu/response/comment_collection"

require_relative "pastvu/validators/type_check"
require_relative "pastvu/validators/value_check"

module Pastvu
  METHODS = {
    photo_info:     "photo.giveForPage",
    comments:       "comment.giveForObj",
    nearest_photos: "photo.giveNearestPhotos",
    by_bounds:      "photo.getByBounds"
  }

  class << self
    def photo_info(cid)
      params = {
        cid: cid
      }

      ParamsValidator.validate! params, __method__

      InformationResponse.new request(__method__, params)
    end

    alias_method :photo_give_for_page, :photo_info

    def photo(cid)
      photo_info(cid).to_photo
    end

    def comments(cid = nil, **params)
      params = {
        cid:     params[:cid] || cid,
        type:    params[:type],
        showDel: params[:showDel] || params[:show_del]
      }.compact

      ParamsValidator.validate! params, __method__

      CommentCollection.new request(__method__, params)
    end

    alias_method :comment_give_for_obj, :comments

    def nearest_photos(geo:, **params)
      params = {
        geo:      geo,
        except:   params[:except],
        distance: params[:distance],
        year:     params[:year],
        year2:    params[:year2],
        type:     params[:type],
        limit:    params[:limit],
        skip:     params[:skip]
      }.compact

      ParamsValidator.validate! params, __method__

      PhotoCollection.new request(__method__, params), params
    end

    alias_method :photo_give_nearest_photos, :nearest_photos

    def by_bounds(geometry:, z:, **params)
      params = {
        geometry:   geometry.instance_of?(Hash) ? geometry : Parser.to_hash(geometry),
        z:          z,
        isPainting: params[:isPainting] || params[:is_painting],
        year:       params[:year],
        year2:      params[:year2],
        localWork:  params[:localWork] || params[:local_work],
        startAt:    params[:startAt] || params[:start_at]
      }.compact

      ParamsValidator.validate! params, __method__

      BoundsResponse.new request(__method__, params)
    end

    alias_method :photo_get_by_bounds, :by_bounds

    def request(method, params)
      Request.new(METHODS[method], params).response
    end

    def config
      @config ||= Configuration.new
    end

    def configure(&block)
      config.configure(&block)
    end
  end
end
