class Pagination
  DEFAULT_LIMIT = 10
  MAX_LIMIT = 50

  def self.call(scope, params)
    # page: 1-based page number; floored to 1 so nil/"0"/junk never go below page 1
    page = [params[:page].to_i, 1].max
    # limit: rows per page; blank falls back to DEFAULT, capped at MAX so a client
    #        can't request an unbounded result set
    limit = [(params[:limit].presence || DEFAULT_LIMIT).to_i, MAX_LIMIT].min
    # skip the rows of the earlier pages, then take limit rows
    offset = (page - 1) * limit
    scope.limit(limit).offset(offset)
  end
end