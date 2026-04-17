package com.thebloghub.model;
import java.sql.Timestamp;

public class Resource {
    private int id;
    private String title;
    private String description;
    private String type;
    private String externalUrl;
    private String visibility;
    private int userId;
    private Timestamp createdAt;
    private String status;
    private String authorName;
    private String authorPhoto;
    private String filePath;       // path to uploaded PDF/DOC/ZIP file
    private String coverImage;     // path to cover/thumbnail image
    private int downloads;

    public Resource() {}

    private int likes;
  private boolean likedByCurrentUser = false;

  public int getLikes() { return likes; }
  public void setLikes(int likes) { this.likes = likes; }
  public boolean isLikedByCurrentUser() { return likedByCurrentUser; }
  public void setLikedByCurrentUser(boolean v) { this.likedByCurrentUser = v; }
    
    public int getId()                         { return id; }
    public void setId(int id)                  { this.id = id; }

    public String getTitle()                   { return title; }
    public void setTitle(String title)         { this.title = title; }

    public String getDescription()             { return description; }
    public void setDescription(String v)       { this.description = v; }

    public String getType()                    { return type; }
    public void setType(String type)           { this.type = type; }

    public String getExternalUrl()             { return externalUrl; }
    public void setExternalUrl(String v)       { this.externalUrl = v; }

    public String getVisibility()              { return visibility; }
    public void setVisibility(String v)        { this.visibility = v; }

    public int getUserId()                     { return userId; }
    public void setUserId(int userId)          { this.userId = userId; }

    public Timestamp getCreatedAt()            { return createdAt; }
    public void setCreatedAt(Timestamp v)      { this.createdAt = v; }

    public String getStatus()                  { return status; }
    public void setStatus(String status)       { this.status = status; }

    public String getAuthorName()              { return authorName; }
    public void setAuthorName(String v)        { this.authorName = v; }

    public String getAuthorPhoto()              { return authorPhoto; }
    public void setAuthorPhoto(String v)        { this.authorPhoto = v; }
    
    public String getFilePath()                { return filePath; }
    public void setFilePath(String filePath)   { this.filePath = filePath; }

    public String getCoverImage()              { return coverImage; }
    public void setCoverImage(String v)        { this.coverImage = v; }

    public int getDownloads()                  { return downloads; }
    public void setDownloads(int downloads)    { this.downloads = downloads; }
}