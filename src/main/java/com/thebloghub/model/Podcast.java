package com.thebloghub.model;

import java.sql.Timestamp;

public class Podcast {
    private int id;
    private String title;
    private String description;
    private String filePath;
    private String mediaType;     // "audio" or "video"
    private int userId;
    private String userEmail;
    private String status;        // pending / approved / rejected
    private Timestamp createdAt;
    private int views;
    private String coverImage;
    private String category;

    // Joined from users
    private String authorName;
    private String authorProfilePhoto;

    private int     likes;
    private boolean likedByCurrentUser;

    public int  getLikes()                       { return likes; }
    public void setLikes(int likes)              { this.likes = likes; }
    public boolean isLikedByCurrentUser()        { return likedByCurrentUser; }
    public void setLikedByCurrentUser(boolean b) { this.likedByCurrentUser = b; }

    public Podcast() {}

    // ─── Getters & Setters ────────────────────────────────────────────
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getFilePath() { return filePath; }
    public void setFilePath(String filePath) { this.filePath = filePath; }

    /** "audio" or "video" — determines which player to render in JSP */
    public String getMediaType() { return mediaType; }
    public void setMediaType(String mediaType) { this.mediaType = mediaType; }

    public boolean isVideo() { return "video".equalsIgnoreCase(mediaType); }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public String getUserEmail() { return userEmail; }
    public void setUserEmail(String userEmail) { this.userEmail = userEmail; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public int getViews() { return views; }
    public void setViews(int views) { this.views = views; }

    public String getCoverImage() { return coverImage; }
    public void setCoverImage(String coverImage) { this.coverImage = coverImage; }

    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }

    public String getAuthorName() { return authorName; }
    public void setAuthorName(String authorName) { this.authorName = authorName; }

    public String getAuthorProfilePhoto() { return authorProfilePhoto; }
    public void setAuthorProfilePhoto(String authorProfilePhoto) { this.authorProfilePhoto = authorProfilePhoto; }
}