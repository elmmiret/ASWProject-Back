module CommunitiesHelper
    def community_banner_style(community)
        if community.banner.attached?
            "background-image: url(#{url_for(community.banner)});"
        else
            "background-color: #374151"
        end
    end
end
