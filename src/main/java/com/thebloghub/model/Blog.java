package com.thebloghub.model;

import java.sql.Timestamp;

public class Blog {

    private int id;
    private String title;
    private String category;
    private String content;
    private String authorEmail;
    private String status;
    private Timestamp createdAt;
    private int views;
    private int likes;
    private int commentsCount;
    private String thumbnail;       // "assets/thumbnails/123_file.jpg"

    // ── Media fields ─────────────────────────────────────────────
    /** Path to the uploaded video file, e.g. "assets/videos/111_clip.mp4" */
    private String videoFile;

    /** YouTube / Vimeo embed URL (optional, used when no file is uploaded) */
    private String videoUrl;

    /**
     * Comma-separated gallery image paths.
     * e.g. "assets/gallery/111_a.jpg,assets/gallery/222_b.jpg"
     */
    private String galleryImages;

    // Joined from users
    private String authorName;
    private String authorBio;
    private String authorPhoto;

    private boolean likedByCurrentUser = false;
    public boolean isLikedByCurrentUser() { return likedByCurrentUser; }
    public void setLikedByCurrentUser(boolean v) { this.likedByCurrentUser = v; }

    // ── Standard getters/setters ─────────────────────────────────
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }
    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }
    public String getAuthorEmail() { return authorEmail; }
    public void setAuthorEmail(String authorEmail) { this.authorEmail = authorEmail; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
    public int getViews() { return views; }
    public void setViews(int views) { this.views = views; }
    public int getLikes() { return likes; }
    public void setLikes(int likes) { this.likes = likes; }
    public int getCommentsCount() { return commentsCount; }
    public void setCommentsCount(int c) { this.commentsCount = c; }
    public String getThumbnail() { return thumbnail; }
    public void setThumbnail(String thumbnail) { this.thumbnail = thumbnail; }
    public String getAuthorName() { return authorName; }
    public void setAuthorName(String authorName) { this.authorName = authorName; }
    public String getAuthorBio() { return authorBio; }
    public void setAuthorBio(String authorBio) { this.authorBio = authorBio; }
    public String getAuthorPhoto() { return authorPhoto; }
    public void setAuthorPhoto(String authorPhoto) { this.authorPhoto = authorPhoto; }

    // ── Media getters/setters ────────────────────────────────────
    public String getVideoFile() { return videoFile; }
    public void setVideoFile(String videoFile) { this.videoFile = videoFile; }

    public String getVideoUrl() { return videoUrl; }
    public void setVideoUrl(String videoUrl) { this.videoUrl = videoUrl; }

    public String getGalleryImages() { return galleryImages; }
    public void setGalleryImages(String galleryImages) { this.galleryImages = galleryImages; }

    public String getExcerpt() {
        if (content == null || content.length() <= 150) return content;
        return content.substring(0, 150) + "...";
    }
}