package com.thebloghub.model;

import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class Comment {

    private int id;
    private int userId;
    private int contentId;
    private String contentType;
    private String comment;
    private Timestamp createdAt;

    private int parentId = 0;
    private List<Comment> replies = new ArrayList<>();
    private int likes = 0;

    /**
     * FIX: whether the currently logged-in user has liked this comment.
     * Populated by InteractionDAO.getComments(id, type, userId).
     * Jackson serializes this to JSON as "likedByCurrentUser": true/false
     * so the JSP JS can render the heart as filled/red on page load.
     */
    private boolean likedByCurrentUser = false;

    private String userName;
    private String userPhoto;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }
    public int getContentId() { return contentId; }
    public void setContentId(int contentId) { this.contentId = contentId; }
    public String getContentType() { return contentType; }
    public void setContentType(String contentType) { this.contentType = contentType; }
    public String getComment() { return comment; }
    public void setComment(String comment) { this.comment = comment; }
    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
    public int getParentId() { return parentId; }
    public void setParentId(int parentId) { this.parentId = parentId; }
    public List<Comment> getReplies() { return replies; }
    public void setReplies(List<Comment> replies) { this.replies = replies; }
    public int getLikes() { return likes; }
    public void setLikes(int likes) { this.likes = likes; }
    public boolean isLikedByCurrentUser() { return likedByCurrentUser; }
    public void setLikedByCurrentUser(boolean v) { this.likedByCurrentUser = v; }
    public String getUserName() { return userName; }
    public void setUserName(String userName) { this.userName = userName; }
    public String getUserPhoto() { return userPhoto; }
    public void setUserPhoto(String userPhoto) { this.userPhoto = userPhoto; }
}