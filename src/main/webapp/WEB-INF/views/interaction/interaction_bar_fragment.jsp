<%-- ================================================================
     fragments/interaction_bar.jsp
     ─────────────────────────────
     REUSABLE FRAGMENT for blog cards, podcast cards, etc.
     Include in any JSP:
       <jsp:include page="/WEB-INF/views/fragments/interaction_bar.jsp">
           <jsp:param name="contentId"   value="${blog.id}"/>
           <jsp:param name="contentType" value="blog"/>
           <jsp:param name="likeCount"   value="${blog.likeCount}"/>
           <jsp:param name="commentCount" value="${blog.commentCount}"/>
           <jsp:param name="shareCount"  value="${blog.shareCount}"/>
           <jsp:param name="viewCount"   value="${blog.views}"/>
           <jsp:param name="isLiked"     value="${blog.isLikedByCurrentUser}"/>
       </jsp:include>
================================================================ --%>
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<c:set var="cid"   value="${param.contentId}"/>
<c:set var="ctype" value="${param.contentType}"/>

<div class="interaction-bar" style="display:flex;gap:6px;align-items:center;flex-wrap:wrap;margin-top:12px;">

    <%-- LIKE BUTTON --%>
    <button class="int-btn ${param.isLiked eq 'true' ? 'liked' : ''}"
            id="likeBtn-${cid}"
            data-liked="${param.isLiked}"
            onclick="toggleLike(${cid}, '${ctype}')"
            style="display:inline-flex;align-items:center;gap:5px;padding:7px 14px;border-radius:20px;border:1.5px solid #e2e8f0;background:white;cursor:pointer;font-size:12px;font-weight:600;color:#64748b;transition:all 0.2s;">
        <span class="like-icon">${param.isLiked eq 'true' ? '❤️' : '🤍'}</span>
        <span id="likeCount-${cid}">${param.likeCount}</span>
    </button>

    <%-- COMMENT BUTTON --%>
    <button class="int-btn"
            onclick="toggleComments(${cid})"
            style="display:inline-flex;align-items:center;gap:5px;padding:7px 14px;border-radius:20px;border:1.5px solid #e2e8f0;background:white;cursor:pointer;font-size:12px;font-weight:600;color:#64748b;">
        💬 <span id="commentCount-${cid}">${param.commentCount}</span>
    </button>

    <%-- SHARE BUTTON --%>
    <button class="int-btn"
            onclick="shareContent(${cid}, '${ctype}')"
            style="display:inline-flex;align-items:center;gap:5px;padding:7px 14px;border-radius:20px;border:1.5px solid #e2e8f0;background:white;cursor:pointer;font-size:12px;font-weight:600;color:#64748b;">
        🔗 <span id="shareCount-${cid}">${param.shareCount}</span>
    </button>

    <%-- VIEW COUNT --%>
    <span style="font-size:12px;color:#94a3b8;margin-left:4px;">
        👁 <span id="viewCount-${cid}">${param.viewCount}</span>
    </span>

</div>

<%-- Collapsible comment panel (hidden by default on cards) --%>
<div id="commentPanel-${cid}"
     style="display:none;margin-top:12px;background:#f8fafc;border-radius:10px;padding:14px;border:1px solid #e2e8f0;">

    <c:choose>
    <c:when test="${sessionScope.user != null}">
        <textarea class="comment-input"
                  id="commentInput-${cid}"
                  rows="2"
                  placeholder="Write a comment..."
                  maxlength="2000"
                  style="width:100%;padding:10px;border:1.5px solid #e2e8f0;border-radius:8px;font-size:13px;resize:none;outline:none;font-family:'Poppins',sans-serif;"></textarea>
        <button id="commentSubmitBtn-${cid}"
                onclick="submitComment(${cid}, '${ctype}')"
                style="margin-top:8px;padding:8px 18px;background:#3b82f6;color:white;border:none;border-radius:8px;font-weight:600;font-size:12px;cursor:pointer;">
            Post
        </button>
    </c:when>
    <c:otherwise>
        <div style="text-align:center;font-size:13px;color:#64748b;">
            <a href="${pageContext.request.contextPath}/auth/login" style="color:#3b82f6;font-weight:600;">Sign in</a> to comment.
        </div>
    </c:otherwise>
    </c:choose>

    <div id="commentList-${cid}" style="margin-top:12px;"></div>

</div>


<%-- ================================================================
     UPDATED VisitorController.java
     — Shows how to wire interactions into blog_detail
================================================================ --%>

/*
Put this in: com/thebloghub/controller/VisitorController.java
Replace your existing blog detail method with this:
*/

@GetMapping("/blog/{id}")
public String blogDetail(
        @PathVariable("id") int id,
        HttpSession session,
        Model model) {

    BlogDAO blogDao     = new BlogDAO();
    InteractionDAO iDao = new InteractionDAO();

    // 1. Load blog
    Blog blog = blogDao.getBlogById(id);
    if (blog == null || !"approved".equals(blog.getStatus()))
        return "redirect:/visitor/blogs";

    // 2. Increment view (tracked via AJAX on page load instead)
    // blogDao.incrementView(id);  ← moved to JS trackView()

    // 3. Get interaction stats
    int likeCount    = iDao.getLikeCount(id, "blog");
    int commentCount = iDao.getCommentCount(id, "blog");
    int shareCount   = iDao.getShareCount(id, "blog");

    // 4. Check if current user liked it
    boolean isLiked = false;
    User currentUser = (User) session.getAttribute("user");
    if (currentUser != null) {
        isLiked = iDao.isLikedByUser(currentUser.getId(), id, "blog");
    }

    // 5. Load comments
    List<Comment> comments = iDao.getComments(id, "blog");

    // 6. Add all to model
    model.addAttribute("blog",         blog);
    model.addAttribute("likeCount",    likeCount);
    model.addAttribute("commentCount", commentCount);
    model.addAttribute("shareCount",   shareCount);
    model.addAttribute("isLiked",      isLiked);
    model.addAttribute("comments",     comments);

    return "visitor/blog_detail";
}

/* ── Podcast detail (same pattern) ─────────────────────── */
@GetMapping("/podcast/{id}")
public String podcastDetail(
        @PathVariable("id") int id,
        HttpSession session,
        Model model) {

    PodcastDAO    podcastDao = new PodcastDAO();
    InteractionDAO iDao      = new InteractionDAO();

    Podcast podcast = podcastDao.getById(id);
    if (podcast == null || !"approved".equals(podcast.getStatus()))
        return "redirect:/visitor/podcasts";

    int likeCount    = iDao.getLikeCount(id, "podcast");
    int commentCount = iDao.getCommentCount(id, "podcast");
    int shareCount   = iDao.getShareCount(id, "podcast");

    boolean isLiked = false;
    User currentUser = (User) session.getAttribute("user");
    if (currentUser != null) {
        isLiked = iDao.isLikedByUser(currentUser.getId(), id, "podcast");
    }

    List<Comment> comments = iDao.getComments(id, "podcast");

    model.addAttribute("podcast",      podcast);
    model.addAttribute("likeCount",    likeCount);
    model.addAttribute("commentCount", commentCount);
    model.addAttribute("shareCount",   shareCount);
    model.addAttribute("isLiked",      isLiked);
    model.addAttribute("comments",     comments);

    return "visitor/podcast_detail";
}
