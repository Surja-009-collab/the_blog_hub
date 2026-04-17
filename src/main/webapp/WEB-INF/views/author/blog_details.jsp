<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn"  uri="http://java.sun.com/jsp/jstl/functions" %>
<%
    response.setHeader("Cache-Control","no-cache,no-store,must-revalidate");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${not empty blog ? blog.title : 'Blog'} — The Blog Hub</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;500;600;700;800&family=Merriweather:ital,wght@0,400;0,700;1,400&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <link href="https://cdn.quilljs.com/1.3.7/quill.snow.css" rel="stylesheet">
    <style>
        :root {
            --primary: #3b82f6;
            --primary-dark: #1d4ed8;
            --primary-light: #eff6ff;
            --text-dark: #0f172a;
            --text-mid: #334155;
            --text-muted: #64748b;
            --bg: #f8fafc;
            --white: #ffffff;
            --border: #e2e8f0;
        }
        *, *::before, *::after { margin:0; padding:0; box-sizing:border-box; }
        body { font-family:'Poppins',sans-serif; background:var(--bg); color:var(--text-dark); }

        /* ════════════════════════════════════════
           PAGE WRAPPER
           ════════════════════════════════════════ */
        .page-body {
            max-width: 860px;
            margin: 0 auto;
            padding: 36px 20px 80px;
        }

        /* ════════════════════════════════════════
           1. TITLE SECTION
           ════════════════════════════════════════ */
        .blog-title-section {
            margin-bottom: 20px;
        }
        .blog-cat-row {
            display: flex; align-items: center; gap: 10px;
            margin-bottom: 14px;
        }
        .back-link {
            display: inline-flex; align-items: center; gap: 5px;
            font-size: 13px; font-weight: 600; color: var(--text-muted);
            text-decoration: none; transition: color 0.2s;
        }
        .back-link:hover { color: var(--primary); }
        .cat-badge {
            background: var(--primary-light); color: var(--primary-dark);
            font-size: 11px; font-weight: 700; padding: 4px 12px;
            border-radius: 20px; letter-spacing: 0.06em; text-transform: uppercase;
        }
        .blog-main-title {
            font-family: 'Merriweather', serif;
            font-size: clamp(24px, 3.5vw, 38px);
            font-weight: 700; line-height: 1.35;
            color: var(--text-dark); margin-bottom: 16px;
        }

        /* ════════════════════════════════════════
           2. AUTHOR ROW
           ════════════════════════════════════════ */
        .author-meta-row {
            display: flex; align-items: center;
            gap: 10px; margin-bottom: 20px;
        }
        .av-img {
            width: 42px; height: 42px; min-width: 42px;
            border-radius: 50%; object-fit: cover;
            border: 2px solid #fff;
            box-shadow: 0 0 0 2.5px var(--primary);
        }
        .av-init {
            width: 42px; height: 42px; min-width: 42px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            display: flex; align-items: center; justify-content: center;
            font-size: 16px; font-weight: 800; color: #fff;
        }
        .av-details { display: flex; flex-direction: column; }
        .av-name { font-weight: 700; font-size: 14px; color: var(--text-dark); }
        .av-sub  { font-size: 12px; color: var(--text-muted); margin-top: 1px; display: flex; align-items: center; gap: 8px; }

        /* ════════════════════════════════════════
           3. LIKE · COMMENT · SHARE BAR
           ════════════════════════════════════════ */
        .action-bar {
            display: flex; align-items: center; gap: 0;
            background: #fff; border: 1px solid var(--border);
            border-radius: 14px; padding: 5px 8px;
            margin-bottom: 28px; width: fit-content;
        }
        .act-btn {
            display: inline-flex; align-items: center; gap: 7px;
            padding: 9px 16px; border: none; background: none;
            font-size: 14px; font-weight: 600; color: var(--text-mid);
            cursor: pointer; border-radius: 10px;
            font-family: 'Poppins', sans-serif;
            transition: background 0.18s, color 0.18s;
            text-decoration: none;
        }
        .act-btn:hover { background: var(--bg); color: var(--text-dark); }
        .act-btn.liked { color: #ef4444; }
        .act-btn.liked i { color: #ef4444; }
        .act-sep { width: 1px; height: 22px; background: var(--border); flex-shrink: 0; }

        /* ════════════════════════════════════════
           4. VIDEO — YouTube-style controls
           ════════════════════════════════════════ */
        .video-wrap {
            width: 100%; background: #000;
            border-radius: 14px; overflow: hidden;
            margin-bottom: 28px;
            position: relative;
        }
        .video-wrap video { width: 100%; display: block; max-height: 480px; object-fit: contain; }
        .video-wrap iframe { width: 100%; height: 460px; border: none; display: block; }

        /* Custom controls bar */
        .v-controls {
            position: absolute; bottom: 0; left: 0; right: 0;
            background: linear-gradient(transparent, rgba(0,0,0,0.82));
            padding: 30px 14px 10px;
            display: flex; flex-direction: column; gap: 6px;
            opacity: 0; transition: opacity 0.25s;
        }
        .video-wrap:hover .v-controls { opacity: 1; }
        /* always show controls when paused */
        .video-wrap.paused .v-controls { opacity: 1; }

        .v-progress { display: flex; align-items: center; gap: 8px; }
        .v-seek {
            flex: 1; height: 4px; border-radius: 4px; cursor: pointer;
            -webkit-appearance: none; appearance: none; outline: none; border: none;
            background: linear-gradient(to right, #fff 0%, rgba(255,255,255,0.3) 0%);
        }
        .v-seek::-webkit-slider-thumb {
            -webkit-appearance: none; appearance: none;
            width: 14px; height: 14px; border-radius: 50%; background: #fff;
            cursor: pointer; box-shadow: 0 0 0 2px rgba(0,0,0,0.25);
            margin-top: -5px;
        }
        .v-seek::-webkit-slider-runnable-track { height: 4px; border-radius: 4px; }
        .v-seek::-moz-range-thumb { width:14px; height:14px; border-radius:50%; background:#fff; border:none; cursor:pointer; }
        .v-seek::-moz-range-track { height:4px; border-radius:4px; background:rgba(255,255,255,0.3); }
        .v-seek::-moz-range-progress { height:4px; border-radius:4px; background:#fff; }
        .v-time { font-size: 11px; color: rgba(255,255,255,0.85); white-space: nowrap; font-weight: 600; }

        .v-btn-row { display: flex; align-items: center; gap: 6px; }
        .v-btn {
            background: none; border: none; color: #fff;
            font-size: 16px; cursor: pointer; padding: 4px 6px;
            transition: opacity 0.2s;
        }
        .v-btn:hover { opacity: 0.75; }
        .v-vol-wrap { display: flex; align-items: center; gap: 4px; }
        .v-vol {
            width: 60px; height: 4px; cursor: pointer;
            -webkit-appearance: none; background: rgba(255,255,255,0.3);
            border-radius: 4px; outline: none;
        }
        .v-vol::-webkit-slider-thumb { -webkit-appearance: none; width: 11px; height: 11px; border-radius: 50%; background: #fff; cursor: pointer; }
        .v-speed {
            background: rgba(0,0,0,0.7); border: 1px solid rgba(255,255,255,0.4);
            color: #fff; font-size: 12px; font-weight: 700; padding: 3px 10px;
            border-radius: 5px; cursor: pointer; font-family: 'Poppins', sans-serif;
            margin-left: auto; outline: none;
        }
        .v-speed option { background: #1e1e1e; color: #fff; }

        /* Big centre play overlay when paused */
        .v-play-overlay {
            position: absolute; inset: 0;
            display: flex; align-items: center; justify-content: center;
            pointer-events: none;
            opacity: 0; transition: opacity 0.2s;
        }
        .video-wrap.paused .v-play-overlay { opacity: 1; }
        .v-play-circle {
            width: 68px; height: 68px; border-radius: 50%;
            background: rgba(0,0,0,0.45); backdrop-filter: blur(4px);
            border: 2px solid rgba(255,255,255,0.7);
            display: flex; align-items: center; justify-content: center;
            font-size: 24px; color: #fff;
        }

        /* ════════════════════════════════════════
           5. BLOG CONTENT
           ════════════════════════════════════════ */
        .blog-content-box {
            background: #fff; border-radius: 16px;
            border: 1px solid var(--border);
            padding: 32px 36px; margin-bottom: 28px;
        }
       /*  .blog-subtitle-box {
            background: var(--primary-light);
            border-radius: 12px;
            padding: 16px 20px;
            margin-bottom: 24px;
            display: flex; align-items: flex-start; gap: 12px;
        }
        .blog-subtitle-icon {
            font-size: 18px; color: var(--primary); flex-shrink: 0; margin-top: 2px;
        }
        .blog-subtitle-text {
            font-size: 15px; font-weight: 600; color: var(--primary-dark);
            line-height: 1.65; font-style: italic; */
        }
        .blog-divider { height: 1px; background: var(--border); margin: 20px 0; }
        .blog-body {
            font-family: 'Merriweather', serif;
            font-size: 15px; line-height: 1.95;
            color: var(--text-mid); white-space: pre-line;
        }
        .blog-body.ql-editor { padding: 0; min-height: unset; }
    .blog-body h1 { font-size: 1.9em; font-weight: 800; margin: 14px 0 6px; color: #0f172a; }
    .blog-body h2 { font-size: 1.5em; font-weight: 700; margin: 12px 0 5px; color: #1e293b; }
    .blog-body h3 { font-size: 1.2em; font-weight: 700; margin: 10px 0 4px; color: #334155; }
    .blog-body ul, .blog-body ol { padding-left: 1.6em; margin: 8px 0; }
    .blog-body li { margin: 4px 0; }
    .blog-body blockquote {
        border-left: 4px solid #6366f1;
        padding: 10px 16px;
        margin: 12px 0;
        color: #475569;
        background: #eef2ff;
        border-radius: 0 8px 8px 0;
    }
    .blog-body pre {
        background: #1e293b;
        color: #e2e8f0;
        border-radius: 8px;
        padding: 14px 18px;
        font-size: 13px;
        overflow-x: auto;
    }
    .blog-body img { max-width: 100%; border-radius: 10px; margin: 10px 0; }
    .blog-body a { color: #6366f1; text-decoration: underline; }

        /* ════════════════════════════════════════
           6. GALLERY SLIDER
           ════════════════════════════════════════ */
        .gallery-section { margin-bottom: 28px; }
        .gallery-head { text-align: center; margin-bottom: 20px; }
        .gallery-head h2 {
            font-family: 'Merriweather', serif;
            font-size: 20px; font-weight: 700;
            letter-spacing: 0.05em; text-transform: uppercase;
            color: var(--text-dark);
        }
        .gallery-head p { font-size: 13px; color: var(--text-muted); margin-top: 5px; }

        .slider-wrap { position: relative; }
        .slider-outer { overflow: hidden; border-radius: 14px; }
        .slider-track {
            display: flex; gap: 14px;
            transition: transform 0.45s cubic-bezier(.4,0,.2,1);
        }
        .slide-item {
            flex-shrink: 0; border-radius: 12px; overflow: hidden;
            position: relative; aspect-ratio: 4/3;
            background: #f1f5f9; cursor: pointer;
            border: 2px solid var(--border);
            transition: transform 0.22s, box-shadow 0.22s;
        }
        .slide-item:hover { transform: translateY(-4px); box-shadow: 0 10px 28px rgba(0,0,0,0.12); }
        .slide-item img { width:100%; height:100%; object-fit:cover; display:block; }
        .slide-label {
            position:absolute; bottom:0; left:0; right:0;
            background:linear-gradient(transparent,rgba(0,0,0,0.62));
            color:#fff; font-size:11px; font-weight:600;
            padding:16px 9px 7px; letter-spacing:0.04em;
        }
        .sl-btn {
            position:absolute; top:50%; transform:translateY(-50%);
            width:42px; height:42px; border-radius:50%;
            background:rgba(255,255,255,0.95); border:1.5px solid var(--border);
            box-shadow:0 3px 12px rgba(0,0,0,0.1); cursor:pointer;
            font-size:15px; color:var(--text-dark);
            display:flex; align-items:center; justify-content:center;
            transition:background 0.2s; z-index:10;
        }
        .sl-btn:hover { background:var(--primary); color:#fff; border-color:var(--primary); }
        .sl-btn.prev { left:-20px; }
        .sl-btn.next { right:-20px; }

        /* Lightbox */
        .lb { display:none; position:fixed; inset:0; background:rgba(0,0,0,0.92); z-index:9999; align-items:center; justify-content:center; flex-direction:column; }
        .lb.open { display:flex; }
        .lb img { max-width:90vw; max-height:80vh; border-radius:10px; object-fit:contain; }
        .lb-x { position:absolute; top:18px; right:24px; font-size:30px; color:#fff; cursor:pointer; background:none; border:none; }
        .lb-x:hover { color:#ef4444; }
        .lb-nav { display:flex; gap:14px; margin-top:16px; }
        .lb-nav button { padding:7px 20px; border-radius:8px; background:rgba(255,255,255,0.12); color:#fff; border:1px solid rgba(255,255,255,0.2); cursor:pointer; font-family:'Poppins',sans-serif; font-size:12px; font-weight:600; }
        .lb-nav button:hover { background:var(--primary); }
        .lb-ctr { color:rgba(255,255,255,0.5); font-size:12px; margin-top:6px; }

        /* ════════════════════════════════════════
           7. AUTHOR DESCRIPTION CARD
           ════════════════════════════════════════ */
        .author-card {
            background: #fff; border-radius: 16px;
            border: 1px solid var(--border);
            padding: 20px 22px; margin-bottom: 28px;
            display: flex; align-items: center; gap: 16px;
        }
        .au-img {
            width: 58px; height: 58px; min-width: 58px;
            border-radius: 50%; object-fit: cover;
            box-shadow: 0 0 0 3px var(--primary-light);
        }
        .au-init {
            width: 58px; height: 58px; min-width: 58px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            display: flex; align-items: center; justify-content: center;
            font-size: 22px; font-weight: 800; color: #fff;
        }
        .au-info { flex: 1; }
        .au-name { font-weight: 700; font-size: 15px; color: var(--text-dark); }
        .au-bio  { font-size: 13px; color: var(--text-muted); margin-top: 3px; line-height: 1.55; }

        /* ════════════════════════════════════════
           8. COMMENTS SECTION
           ════════════════════════════════════════ */
        .comments-section {
            background: #fff; border-radius: 16px;
            border: 1px solid var(--border); padding: 26px 28px;
            margin-bottom: 28px;
        }
        .comments-heading {
            font-family: 'Merriweather', serif;
            font-size: 17px; font-weight: 700;
            color: var(--text-dark); margin-bottom: 20px;
            display: flex; align-items: center; gap: 8px;
        }
        .cmt-count-pill {
            background: var(--primary-light); color: var(--primary-dark);
            font-size: 11px; font-weight: 700; padding: 3px 10px; border-radius: 20px;
        }

        /* Comment input row */
        .cmt-input-row {
            display: flex; gap: 10px;
            align-items: center; margin-bottom: 24px;
        }
        .cmt-input-row input[type="text"] {
            flex: 1; padding: 11px 15px;
            border: 1.5px solid var(--border); border-radius: 10px;
            font-size: 14px; font-family: 'Poppins', sans-serif;
            background: #f8fafc; outline: none; color: var(--text-dark);
            transition: 0.2s;
        }
        .cmt-input-row input:focus { border-color: var(--primary); background: #fff; box-shadow: 0 0 0 3px rgba(59,130,246,0.08); }
        .cmt-post-btn {
            padding: 11px 20px; background: var(--primary);
            color: #fff; border: none; border-radius: 10px;
            font-weight: 700; font-size: 13px; cursor: pointer;
            font-family: 'Poppins', sans-serif; transition: opacity 0.2s;
            white-space: nowrap;
        }
        .cmt-post-btn:hover { opacity: 0.88; }

        /* Comment list */
        .cmt-list { display: flex; flex-direction: column; gap: 0; }
        .cmt-item {
            display: flex; gap: 14px;
            padding: 18px 0;
            border-bottom: 1px solid var(--border);
        }
        .cmt-item:last-child { border-bottom: none; }
        .cmt-av {
            width: 44px; height: 44px; min-width: 44px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            display: flex; align-items: center; justify-content: center;
            color: #fff; font-size: 15px; font-weight: 800; flex-shrink: 0;
            overflow: hidden;
        }
        .cmt-av img {
            width: 100%; height: 100%; object-fit: cover; border-radius: 50%;
        }
        /* No bubble box — flat content area */
        .cmt-bubble {
            flex: 1; padding: 0;
            background: none; border: none; border-radius: 0;
        }
        .cmt-name { font-weight: 700; font-size: 14px; color: var(--text-dark); }
        .cmt-date-line { font-size: 12px; color: var(--text-muted); margin-top: 2px; margin-bottom: 6px; }
        .cmt-text { font-size: 13px; color: var(--text-mid); line-height: 1.65; }
        .cmt-footer {
            display: flex; align-items: center; gap: 16px;
            margin-top: 10px;
        }
        .cmt-actions-row {
            display: flex; align-items: center; gap: 16px;
        }
        .cmt-action {
            display: inline-flex; align-items: center; gap: 5px;
            font-size: 13px; font-weight: 600; color: var(--text-muted);
            cursor: pointer; background: none; border: none;
            font-family: 'Poppins', sans-serif; padding: 0;
            transition: color 0.18s;
        }
        .cmt-action:hover { color: var(--primary); }
        .cmt-action.cmt-liked { color: #ef4444; }
        .cmt-action.cmt-liked i { color: #ef4444; }

        /* Reply box (hidden by default) */
        .reply-box {
            display: none; margin-top: 12px;
            gap: 8px; align-items: center;
        }
        .reply-box.open { display: flex; }
        .reply-box input[type="text"] {
            flex: 1; padding: 9px 13px;
            border: 1.5px solid var(--border); border-radius: 8px;
            font-size: 13px; font-family: 'Poppins', sans-serif;
            background: #fff; outline: none; color: var(--text-dark);
            transition: 0.2s;
        }
        .reply-box input:focus { border-color: var(--primary); }
        .reply-submit {
            padding: 9px 16px; background: var(--primary); color: #fff;
            border: none; border-radius: 8px; font-size: 12px;
            font-weight: 700; cursor: pointer; font-family: 'Poppins', sans-serif;
        }

        /* Replies */
        .replies-list { margin-top: 12px; margin-left: 0; display: flex; flex-direction: column; gap: 0; }
        .reply-item {
            display: flex; gap: 12px;
            padding: 14px 0 14px 10px;
            border-left: 2px solid var(--border);
            margin-bottom: 2px;
        }
        .reply-av {
            width: 36px; height: 36px; min-width: 36px;
            border-radius: 50%; background: linear-gradient(135deg, #6366f1, #4f46e5);
            display: flex; align-items: center; justify-content: center;
            color: #fff; font-size: 12px; font-weight: 800; flex-shrink: 0;
            overflow: hidden;
        }
        .reply-av img {
            width: 100%; height: 100%; object-fit: cover; border-radius: 50%;
        }
        /* No bubble box on replies either */
        .reply-bubble {
            flex: 1; padding: 0;
            background: none; border: none; border-radius: 0;
        }
        .reply-name { font-weight: 700; font-size: 13px; color: var(--text-dark); }
        .reply-date-line { font-size: 11px; color: var(--text-muted); margin-top: 2px; margin-bottom: 5px; }
        .reply-text { font-size: 12px; color: var(--text-mid); line-height: 1.6; }
        .reply-footer {
            display: flex; align-items: center; gap: 14px;
            margin-top: 8px;
        }
        .reply-actions-row {
            display: flex; align-items: center; gap: 14px;
        }
        .reply-action {
            display: inline-flex; align-items: center; gap: 4px;
            font-size: 12px; font-weight: 600; color: var(--text-muted);
            cursor: pointer; background: none; border: none;
            font-family: 'Poppins', sans-serif; padding: 0;
            transition: color 0.18s;
        }
        .reply-action:hover { color: var(--primary); }
        .reply-action.cmt-liked { color: #ef4444; }
        .reply-action.cmt-liked i { color: #ef4444; }

        .no-cmt { text-align: center; color: var(--text-muted); font-size: 14px; padding: 28px 0; }
        .no-cmt i { font-size: 28px; display: block; margin-bottom: 8px; color: #cbd5e1; }

        .login-prompt {
            font-size: 13px; color: var(--text-muted); padding: 11px 14px;
            background: #f8fafc; border: 1px solid var(--border);
            border-radius: 10px; margin-bottom: 20px;
        }
        .login-prompt a { color: var(--primary); font-weight: 700; text-decoration: none; }

        /* ════════════════════════════════════════
           9. RELATED POSTS
           ════════════════════════════════════════ */
        .related-section { margin-bottom: 28px; }
        .related-title {
            font-family: 'Merriweather', serif;
            font-size: 18px; font-weight: 700;
            color: var(--text-dark); margin-bottom: 16px; text-align: center;
        }
        .related-grid { display: grid; grid-template-columns: repeat(auto-fill,minmax(220px,1fr)); gap: 14px; }
        .rel-card {
            background: #fff; border-radius: 14px;
            border: 1px solid var(--border); overflow: hidden;
            text-decoration: none; color: inherit; display: block;
            transition: transform 0.2s, box-shadow 0.2s;
        }
        .rel-card:hover { transform: translateY(-4px); box-shadow: 0 10px 26px rgba(0,0,0,0.09); }
        .rel-card img { width:100%; height:120px; object-fit:cover; display:block; }
        .rel-no-img { width:100%; height:120px; background:linear-gradient(135deg,#dbeafe,#e0e7ff); display:flex; align-items:center; justify-content:center; font-size:26px; color:#a5b4fc; }
        .rel-body { padding: 10px 13px 13px; }
        .rel-t { font-size:13px; font-weight:700; color:var(--text-dark); line-height:1.45; display:-webkit-box; -webkit-line-clamp:2; -webkit-box-orient:vertical; overflow:hidden; }
        .rel-m { font-size:11px; color:var(--text-muted); margin-top:4px; }

        /* Toast */
        .toast { position:fixed; bottom:24px; right:24px; background:var(--text-dark); color:#fff; padding:11px 18px; border-radius:10px; font-size:13px; font-weight:600; opacity:0; transition:opacity 0.3s; z-index:9000; pointer-events:none; }
        .toast.show { opacity:1; }

        /* Share modal */
        .share-overlay {
            display:none; position:fixed; inset:0;
            background:rgba(0,0,0,0.5); z-index:8000;
            align-items:flex-end; justify-content:center;
        }
        .share-overlay.open { display:flex; }
        .share-sheet {
            background:#fff; border-radius:20px 20px 0 0;
            width:100%; max-width:500px;
            padding:24px 24px 32px;
            animation: slideUp 0.25s ease;
        }
        @keyframes slideUp { from { transform:translateY(60px); opacity:0; } to { transform:translateY(0); opacity:1; } }
        .share-sheet-title {
            font-weight:700; font-size:16px; color:var(--text-dark);
            text-align:center; margin-bottom:22px;
        }
        .share-options {
            display:grid; grid-template-columns:repeat(4,1fr); gap:14px;
            margin-bottom:20px;
        }
        .share-opt {
            display:flex; flex-direction:column; align-items:center; gap:8px;
            cursor:pointer; text-decoration:none;
        }
        .share-opt-icon {
            width:54px; height:54px; border-radius:50%;
            display:flex; align-items:center; justify-content:center;
            font-size:22px; transition:transform 0.2s;
        }
        .share-opt:hover .share-opt-icon { transform:scale(1.08); }
        .share-opt-label { font-size:12px; font-weight:600; color:var(--text-mid); }
        .share-copy-row {
            display:flex; gap:8px; align-items:center;
            background:#f8fafc; border:1.5px solid var(--border);
            border-radius:10px; padding:10px 14px;
        }
        .share-copy-url { flex:1; font-size:12px; color:var(--text-muted); overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
        .share-copy-btn {
            padding:7px 16px; background:var(--primary); color:#fff;
            border:none; border-radius:8px; font-size:12px; font-weight:700;
            cursor:pointer; font-family:'Poppins',sans-serif; white-space:nowrap;
        }
        .share-close {
            display:block; width:100%; margin-top:14px;
            padding:12px; background:#f1f5f9; border:none;
            border-radius:10px; font-size:14px; font-weight:600;
            color:var(--text-mid); cursor:pointer; font-family:'Poppins',sans-serif;
        }

        @media(max-width:640px) {
            .page-body { padding:20px 14px 60px; }
            .blog-content-box { padding:20px 18px; }
            .comments-section { padding:20px 16px; }
            .v-controls { opacity:1; }
        }
    </style>
</head>
<body>

<%-- ══ NAVBAR (unchanged) ══ --%>
<jsp:include page="navbar.jsp" />

<div class="page-body">

    <%-- ════ 1. TITLE ════ --%>
    <div class="blog-title-section">
        <div class="blog-cat-row">
            <a href="javascript:history.back()" class="back-link">
                <i class="fa-solid fa-arrow-left"></i> Back
            </a>
            <span class="cat-badge">${blog.category}</span>
        </div>
        <h1 class="blog-main-title">${blog.title}</h1>
    </div>

    <%-- ════ 2. AUTHOR ROW ════ --%>
    <div class="author-meta-row">
        <c:set var="afl" value="${not empty blog.authorName ? blog.authorName.substring(0,1).toUpperCase() : 'A'}"/>
        <c:choose>
            <c:when test="${not empty blog.authorPhoto}">
                <img class="av-img" src="${pageContext.request.contextPath}/${blog.authorPhoto}" alt="${blog.authorName}"
                     onerror="this.style.display='none';this.nextElementSibling.style.display='flex';">
                <div class="av-init" style="display:none;">${afl}</div>
            </c:when>
            <c:otherwise><div class="av-init">${afl}</div></c:otherwise>
        </c:choose>
        <div class="av-details">
            <span class="av-name">${not empty blog.authorName ? blog.authorName : 'Author'}</span>
            <span class="av-sub">
                <fmt:formatDate value="${blog.createdAt}" pattern="MMMM dd, yyyy"/>
                <span>·</span>
                <i class="fa-regular fa-eye"></i> ${blog.views} views
            </span>
        </div>
    </div>

    <%-- ════ 3. LIKE · COMMENT · SHARE ════ --%>
    <div class="action-bar">
        <button class="act-btn ${isLiked ? 'liked' : ''}" id="likeBtn" onclick="doLike()">
            <i class="${isLiked ? 'fa-solid' : 'fa-regular'} fa-heart"
               style="${isLiked ? 'color:#ef4444' : ''}"></i>
            <span id="likeCount">${likeCount}</span> Likes
        </button>
        <div class="act-sep"></div>
        <button class="act-btn" onclick="scrollToComments()">
            <i class="fa-regular fa-comment"></i>
            <span id="cmtCountBadge">${commentCount}</span> Comments
        </button>
        <div class="act-sep"></div>
        <button class="act-btn" onclick="openShare()">
            <i class="fa-solid fa-share-nodes"></i> Share
        </button>
    </div>

    <%-- ════ 4. VIDEO ════ --%>
    <c:choose>
        <c:when test="${not empty blog.videoFile}">
            <div class="video-wrap paused" id="videoWrap" onclick="togglePlay(event)">
                <video id="blogVid" src="${pageContext.request.contextPath}/${blog.videoFile}" preload="metadata"></video>

                <%-- Big play overlay --%>
                <div class="v-play-overlay">
                    <div class="v-play-circle" id="centerIcon">
                        <i class="fa-solid fa-play" style="margin-left:3px;"></i>
                    </div>
                </div>

                <%-- Controls bar --%>
                <div class="v-controls" id="vControls" onclick="event.stopPropagation()">
                    <div class="v-progress">
                        <input type="range" class="v-seek" id="vSeek" value="0" min="0" step="0.1"
                               oninput="seekVideo(this.value)" onclick="event.stopPropagation()">
                        <span class="v-time" id="vTime">0:00 / 0:00</span>
                    </div>
                    <div class="v-btn-row">
                        <button class="v-btn" id="playPauseBtn" onclick="togglePlay(event)">
                            <i class="fa-solid fa-play" id="ppIcon"></i>
                        </button>
                        <div class="v-vol-wrap">
                            <button class="v-btn" onclick="toggleMute(event)">
                                <i class="fa-solid fa-volume-high" id="volIcon"></i>
                            </button>
                            <input type="range" class="v-vol" id="vVol" value="1" min="0" max="1" step="0.05"
                                   oninput="setVolume(this.value)" onclick="event.stopPropagation()">
                        </div>
                        <select class="v-speed" onchange="setSpeed(this.value)" onclick="event.stopPropagation()">
                            <option value="0.25">0.25×</option>
                            <option value="0.5">0.5×</option>
                            <option value="0.75">0.75×</option>
                            <option value="1" selected>1×</option>
                            <option value="1.25">1.25×</option>
                            <option value="1.5">1.5×</option>
                            <option value="2">2×</option>
                        </select>

                    </div>
                </div>
            </div>
        </c:when>
        <c:when test="${not empty blog.videoUrl}">
            <div class="video-wrap" style="border-radius:14px;overflow:hidden;margin-bottom:28px;">
                <iframe src="${blog.videoUrl}" allowfullscreen></iframe>
            </div>
        </c:when>
    </c:choose>

    <%-- ════ 5. BLOG CONTENT ════ --%>
    <div class="blog-content-box">
        <%-- Subtitle / excerpt box --%>
        <c:if test="${not empty blog.content && fn:length(blog.content) > 0}">
            <c:set var="clen" value="${fn:length(blog.content)}"/>
            <c:set var="subLen" value="${clen > 200 ? 200 : clen}"/>
            
            <div class="blog-divider"></div>
        </c:if>
        <div class="blog-body ql-editor" style="white-space:normal; padding:0;">${blog.content}</div>
    </div>

    <%-- ════ 6. GALLERY ════ --%>
    <c:if test="${not empty blog.galleryImages}">
    <div class="gallery-section">

        <div class="slider-wrap">
            <div class="slider-outer">
                <div class="slider-track" id="sliderTrack">
                    <c:set var="galleryList" value="${fn:split(blog.galleryImages, ',')}"/>
                    <c:forEach items="${galleryList}" var="imgPath" varStatus="st">
                        <c:set var="trimmed" value="${fn:trim(imgPath)}"/>
                        <c:if test="${not empty trimmed}">
                            <div class="slide-item" onclick="openLb(${st.index})">
                                <img src="${pageContext.request.contextPath}/${trimmed}" alt="Photo ${st.index+1}"
                                     onerror="this.parentElement.style.display='none'">
                                <div class="slide-label">Photo ${st.index+1}</div>
                            </div>
                        </c:if>
                    </c:forEach>
                </div>
            </div>
            <button class="sl-btn prev" onclick="slideGallery(-1)"><i class="fa-solid fa-chevron-left"></i></button>
            <button class="sl-btn next" onclick="slideGallery(1)"><i class="fa-solid fa-chevron-right"></i></button>
        </div>
    </div>
    </c:if>

    <%-- Lightbox --%>
    <div class="lb" id="lb" onclick="closeLbOutside(event)">
        <button class="lb-x" onclick="closeLb()">×</button>
        <img id="lbImg" src="" alt="">
        <div class="lb-ctr" id="lbCtr"></div>
        <div class="lb-nav">
            <button onclick="lbNav(-1)"><i class="fa-solid fa-chevron-left"></i> Prev</button>
            <button onclick="lbNav(1)">Next <i class="fa-solid fa-chevron-right"></i></button>
        </div>
    </div>

    <%-- ════ 7. AUTHOR DESCRIPTION ════ --%>
    <div class="author-card">
        <c:choose>
            <c:when test="${not empty blog.authorPhoto}">
                <img class="au-img" src="${pageContext.request.contextPath}/${blog.authorPhoto}" alt="${blog.authorName}"
                     onerror="this.style.display='none';this.nextElementSibling.style.display='flex';">
                <div class="au-init" style="display:none;">${afl}</div>
            </c:when>
            <c:otherwise><div class="au-init">${afl}</div></c:otherwise>
        </c:choose>
        <div class="au-info">
            <div class="au-name">${not empty blog.authorName ? blog.authorName : 'Author'}</div>
            <div class="au-bio">${not empty blog.authorBio ? blog.authorBio : 'A passionate writer on The Blog Hub.'}</div>
        </div>
    </div>

    <%-- ════ 8. COMMENTS ════ --%>
    <div class="comments-section" id="commentsSection">
        <div class="comments-heading">
            <i class="fa-regular fa-comments" style="color:var(--primary)"></i>
            ${commentCount} Comments
            <span class="cmt-count-pill" id="cmtPill">${commentCount}</span>
        </div>

        <%-- Input (logged in users only) --%>
        <%-- Author stores userEmail in session, visitor may store user object --%>
        <c:choose>
            <c:when test="${not empty sessionScope.userEmail or not empty sessionScope.user}">
                <div class="cmt-input-row">
                    <input type="text" id="cmtInput" placeholder="Write a comment..." maxlength="500">
                    <button class="cmt-post-btn" onclick="postComment()">Post</button>
                </div>
            </c:when>
            <c:otherwise>
                <div class="login-prompt">
                    <a href="${pageContext.request.contextPath}/auth/login">Login</a> to leave a comment.
                </div>
            </c:otherwise>
        </c:choose>

        <%-- Comment list --%>
        <div class="cmt-list" id="cmtList">
            <c:choose>
                <c:when test="${empty comments}">
                    <div class="no-cmt">
                        <i class="fa-regular fa-comment-dots"></i>
                        No comments yet. Be the first!
                    </div>
                </c:when>
                <c:otherwise>
                    <c:forEach items="${comments}" var="cm" varStatus="cs">
                        <c:set var="cfl" value="${not empty cm.userName ? cm.userName.substring(0,1).toUpperCase() : 'U'}"/>
                        <div class="cmt-item" id="cmt-${cm.id}">
                            <%-- Avatar --%>
                            <div class="cmt-av">
                                <c:choose>
                                    <c:when test="${not empty cm.userPhoto}">
                                        <img src="${pageContext.request.contextPath}/${cm.userPhoto}" alt="${cm.userName}"
                                             onerror="this.parentElement.innerHTML='${cfl}';">
                                    </c:when>
                                    <c:otherwise>${cfl}</c:otherwise>
                                </c:choose>
                            </div>
                            <div style="flex:1;">
                                <%-- Flat content, no bubble box --%>
                                <div class="cmt-bubble">
                                    <div class="cmt-name">${not empty cm.userName ? cm.userName : 'Anonymous'}</div>
                                    <div class="cmt-date-line">
                                        <fmt:formatDate value="${cm.createdAt}" pattern="MMM dd, yyyy"/>
                                    </div>
                                    <div class="cmt-text">${cm.comment}</div>
                                    <div class="cmt-footer">
                                        <button class="cmt-action ${cm.likedByCurrentUser ? 'cmt-liked' : ''}"
                                                id="cmtLike-${cm.id}"
                                                onclick="likeComment(${cm.id}, this)">
                                            <i class="${cm.likedByCurrentUser ? 'fa-solid' : 'fa-regular'} fa-heart"
                                               style="${cm.likedByCurrentUser ? 'color:#ef4444' : ''}"></i>
                                            <span class="clc">${not empty cm.likes ? cm.likes : 0}</span>
                                        </button>
                                        <button class="cmt-action" onclick="toggleReply('reply-${cm.id}')">
                                            <i class="fa-regular fa-comment"></i> Reply
                                        </button>
                                    </div>
                                </div>

                                <%-- Reply input box --%>
                                <div class="reply-box" id="reply-${cm.id}">
                                    <input type="text" placeholder="Write a reply..." maxlength="400"
                                           id="replyInput-${cm.id}">
                                    <button class="reply-submit" onclick="postReply(${cm.id}, '${cm.id}')">Reply</button>
                                </div>

                                <%-- Existing replies --%>
                                <c:if test="${not empty cm.replies}">
                                    <div class="replies-list" id="replies-${cm.id}">
                                        <c:forEach items="${cm.replies}" var="rp">
                                            <c:set var="rfl" value="${not empty rp.userName ? rp.userName.substring(0,1).toUpperCase() : 'U'}"/>
                                            <div class="reply-item" id="rp-${rp.id}">
                                                <div class="reply-av">
                                                    <c:choose>
                                                        <c:when test="${not empty rp.userPhoto}">
                                                            <img src="${pageContext.request.contextPath}/${rp.userPhoto}" alt="${rp.userName}"
                                                                 onerror="this.parentElement.innerHTML='${rfl}';">
                                                        </c:when>
                                                        <c:otherwise>${rfl}</c:otherwise>
                                                    </c:choose>
                                                </div>
                                                <div style="flex:1;">
                                                    <div class="reply-bubble">
                                                        <div class="reply-name">${not empty rp.userName ? rp.userName : 'Anonymous'}</div>
                                                        <div class="reply-date-line">
                                                            <fmt:formatDate value="${rp.createdAt}" pattern="MMM dd, yyyy"/>
                                                        </div>
                                                        <div class="reply-text">${rp.comment}</div>
                                                        <div class="reply-footer">
                                                            <button class="reply-action ${rp.likedByCurrentUser ? 'cmt-liked' : ''}"
                                                                    id="cmtLike-${rp.id}"
                                                                    onclick="likeComment(${rp.id}, this)">
                                                                <i class="${rp.likedByCurrentUser ? 'fa-solid' : 'fa-regular'} fa-heart"
                                                                   style="${rp.likedByCurrentUser ? 'color:#ef4444' : ''}"></i>
                                                                <span class="clc">${not empty rp.likes ? rp.likes : 0}</span>
                                                            </button>
                                                            <button class="reply-action" onclick="toggleReply('reply-${cm.id}')">
                                                                <i class="fa-regular fa-comment"></i> Reply
                                                            </button>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        </c:forEach>
                                    </div>
                                </c:if>
                                <c:if test="${empty cm.replies}">
                                    <div class="replies-list" id="replies-${cm.id}"></div>
                                </c:if>
                            </div>
                        </div>
                    </c:forEach>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    <%-- ════ 9. RELATED POSTS ════ --%>
    <c:if test="${not empty related}">
    <div class="related-section">
        <div class="related-title">Related Posts</div>
        <div class="related-grid">
            <c:forEach items="${related}" var="rb">
                <a href="${pageContext.request.contextPath}/author/blog/${rb.id}" class="rel-card">
                    <c:choose>
                        <c:when test="${not empty rb.thumbnail}">
                            <img src="${pageContext.request.contextPath}/${rb.thumbnail}" alt="${rb.title}"
                                 onerror="this.style.display='none';this.nextElementSibling.style.display='flex';">
                            <div class="rel-no-img" style="display:none;"><i class="fa-regular fa-image"></i></div>
                        </c:when>
                        <c:otherwise><div class="rel-no-img"><i class="fa-regular fa-image"></i></div></c:otherwise>
                    </c:choose>
                    <div class="rel-body">
                        <div class="rel-t">${rb.title}</div>
                        <div class="rel-m">${rb.category} · ${not empty rb.authorName ? rb.authorName : 'Author'}</div>
                    </div>
                </a>
            </c:forEach>
        </div>
    </div>
    </c:if>

</div><%-- /page-body --%>

<%-- Share Modal --%>
<div class="share-overlay" id="shareOverlay" onclick="closeShareOutside(event)">
    <div class="share-sheet">
        <div class="share-sheet-title">Share This Post</div>
        <div class="share-options">
            <a class="share-opt" id="waShare" href="#" target="_blank" onclick="doShare('whatsapp')">
                <div class="share-opt-icon" style="background:#dcfce7;">
                    <i class="fa-brands fa-whatsapp" style="color:#25d366;"></i>
                </div>
                <span class="share-opt-label">WhatsApp</span>
            </a>
            <a class="share-opt" id="emailShare" href="#" onclick="doShare('email')">
                <div class="share-opt-icon" style="background:#fef3c7;">
                    <i class="fa-solid fa-envelope" style="color:#f59e0b;"></i>
                </div>
                <span class="share-opt-label">Email</span>
            </a>
            <a class="share-opt" id="twitterShare" href="#" target="_blank" onclick="doShare('twitter')">
                <div class="share-opt-icon" style="background:#f0f9ff;">
                    <i class="fa-brands fa-x-twitter" style="color:#1d9bf0;"></i>
                </div>
                <span class="share-opt-label">Twitter/X</span>
            </a>
            <a class="share-opt" id="fbShare" href="#" target="_blank" onclick="doShare('facebook')">
                <div class="share-opt-icon" style="background:#eff6ff;">
                    <i class="fa-brands fa-facebook-f" style="color:#1877f2;"></i>
                </div>
                <span class="share-opt-label">Facebook</span>
            </a>
        </div>
        <div class="share-copy-row">
            <span class="share-copy-url" id="shareLinkText"></span>
            <button class="share-copy-btn" onclick="copyShareLink()">Copy</button>
        </div>
        <button class="share-close" onclick="closeShare()">Cancel</button>
    </div>
</div>

<div class="toast" id="toast"></div>
<jsp:include page="footer.jsp" />

<script>
var CTX      = '${pageContext.request.contextPath}';
var BLOGID   = ${not empty blog ? blog.id : 0};
// Current user info for instant DOM rendering (empty string if not set)
var CUR_NAME  = '${not empty sessionScope.user ? sessionScope.user.fullName : (not empty sessionScope.userEmail ? sessionScope.userEmail : "")}';
var CUR_PHOTO = '${not empty sessionScope.user ? sessionScope.user.profilePhoto : ""}';

/* ════════════════════════════════════════════
   VIDEO PLAYER
   ════════════════════════════════════════════ */
var vid  = document.getElementById('blogVid');
var wrap = document.getElementById('videoWrap');
var ppIcon = document.getElementById('ppIcon');
var centerIcon = document.getElementById('centerIcon');

function togglePlay(e) {
    if (!vid) return;
    if (e) e.stopPropagation();
    if (vid.paused) {
        vid.play();
        wrap.classList.remove('paused');
        ppIcon.className = 'fa-solid fa-pause';
    } else {
        vid.pause();
        wrap.classList.add('paused');
        ppIcon.className = 'fa-solid fa-play';
    }
}
if (vid) {
    vid.addEventListener('timeupdate', function() {
        var seek = document.getElementById('vSeek');
        if (seek && vid.duration) {
            var pct = (vid.currentTime / vid.duration) * 100;
            seek.value = pct;
            seek.style.background = 'linear-gradient(to right, #ffffff ' + pct + '%, rgba(255,255,255,0.28) ' + pct + '%)';
        }
        document.getElementById('vTime').textContent = fmtTime(vid.currentTime) + ' / ' + fmtTime(vid.duration);
    });
    vid.addEventListener('loadedmetadata', function() {
        document.getElementById('vSeek').max = 100;
        document.getElementById('vTime').textContent = '0:00 / ' + fmtTime(vid.duration);
    });
    vid.addEventListener('ended', function() {
        wrap.classList.add('paused');
        ppIcon.className = 'fa-solid fa-rotate-right';
    });
}
function seekVideo(val) {
    if (vid && vid.duration) {
        vid.currentTime = (val / 100) * vid.duration;
        var seek = document.getElementById('vSeek');
        seek.style.background = 'linear-gradient(to right, #ffffff ' + val + '%, rgba(255,255,255,0.28) ' + val + '%)';
    }
}
function setVolume(val) {
    if (!vid) return;
    vid.volume = val;
    var icon = document.getElementById('volIcon');
    if (val == 0) icon.className = 'fa-solid fa-volume-xmark';
    else if (val < 0.5) icon.className = 'fa-solid fa-volume-low';
    else icon.className = 'fa-solid fa-volume-high';
}
function toggleMute(e) {
    if (e) e.stopPropagation();
    if (!vid) return;
    vid.muted = !vid.muted;
    document.getElementById('volIcon').className = vid.muted ? 'fa-solid fa-volume-xmark' : 'fa-solid fa-volume-high';
}
function setSpeed(val) { if (vid) vid.playbackRate = parseFloat(val); }

function fmtTime(s) {
    if (!s || isNaN(s)) return '0:00';
    var m = Math.floor(s/60), sec = Math.floor(s%60);
    return m + ':' + (sec < 10 ? '0' : '') + sec;
}

/* ════════════════════════════════════════════
   GALLERY SLIDER
   ════════════════════════════════════════════ */
var sliderPos=0, VISIBLE=5, ITEM_W=0, GAP=14;
function calcSlider(){
    var t=document.getElementById('sliderTrack'); if(!t) return;
    var items=t.querySelectorAll('.slide-item'); if(!items.length) return;
    ITEM_W=(t.parentElement.offsetWidth - GAP*(VISIBLE-1))/VISIBLE;
    items.forEach(function(el){el.style.width=ITEM_W+'px';});
    updateSlider();
}
function updateSlider(){
    var t=document.getElementById('sliderTrack');
    if(t) t.style.transform='translateX(-'+(sliderPos*(ITEM_W+GAP))+'px)';
}
function slideGallery(dir){
    var t=document.getElementById('sliderTrack'); if(!t) return;
    var max=Math.max(0,t.querySelectorAll('.slide-item').length-VISIBLE);
    sliderPos=Math.max(0,Math.min(sliderPos+dir,max));
    updateSlider();
}

/* Lightbox */
var lbImgs=[],lbIdx=0;
(function(){document.querySelectorAll('.slide-item img').forEach(function(i){lbImgs.push(i.src);});})();
function openLb(i){
    lbIdx=i;
    document.getElementById('lbImg').src=lbImgs[i];
    document.getElementById('lbCtr').textContent=(i+1)+' / '+lbImgs.length;
    document.getElementById('lb').classList.add('open');
    document.body.style.overflow='hidden';
}
function closeLb(){document.getElementById('lb').classList.remove('open');document.body.style.overflow='';}
function closeLbOutside(e){if(e.target.id==='lb')closeLb();}
function lbNav(d){
    lbIdx=(lbIdx+d+lbImgs.length)%lbImgs.length;
    document.getElementById('lbImg').src=lbImgs[lbIdx];
    document.getElementById('lbCtr').textContent=(lbIdx+1)+' / '+lbImgs.length;
}
document.addEventListener('keydown',function(e){
    if(e.key==='Escape')closeLb();
    if(e.key==='ArrowLeft')lbNav(-1);
    if(e.key==='ArrowRight')lbNav(1);
});

/* ════════════════════════════════════════════
   LIKE BLOG
   ════════════════════════════════════════════ */
function doLike(){
    fetch(CTX+'/interact/like',{
        method:'POST',
        headers:{'Content-Type':'application/x-www-form-urlencoded'},
        body:'contentId='+BLOGID+'&contentType=blog'
    })
    .then(function(r){return r.text();})
    .then(function(res){
        var p=res.split(':'), state=p[0], cnt=p[1];
        var btn=document.getElementById('likeBtn');
        var icon=btn.querySelector('i');
        var liked=state==='liked';
        btn.classList.toggle('liked',liked);
        icon.className=liked?'fa-solid fa-heart':'fa-regular fa-heart';
        icon.style.color=liked?'#ef4444':'';
        document.getElementById('likeCount').textContent=cnt;
    })
    .catch(function(){showToast('Please login to like.');});
}

/* ════════════════════════════════════════════
   LIKE COMMENT
   ════════════════════════════════════════════ */
function likeComment(commentId, btn) {
    fetch(CTX+'/interact/comment-like',{
        method:'POST',
        headers:{'Content-Type':'application/x-www-form-urlencoded'},
        body:'commentId='+commentId
    })
    .then(function(r){return r.text();})
    .then(function(res){
        var p=res.split(':'), state=p[0], cnt=p[1];
        var icon=btn.querySelector('i');
        var liked=state==='liked';
        btn.classList.toggle('cmt-liked',liked);
        icon.className=liked?'fa-solid fa-heart':'fa-regular fa-heart';
        icon.style.color=liked?'#ef4444':'';
        btn.querySelector('.clc').textContent=cnt||0;
    })
    .catch(function(){showToast('Please login to like.');});
}

/* ════════════════════════════════════════════
   TOGGLE REPLY BOX
   ════════════════════════════════════════════ */
function toggleReply(id){
    var box=document.getElementById(id);
    if(!box) return;
    if(box.classList.contains('open')){
        box.classList.remove('open');
    } else {
        document.querySelectorAll('.reply-box.open').forEach(function(b){b.classList.remove('open');});
        box.classList.add('open');
        box.querySelector('input').focus();
    }
}

/* ════════════════════════════════════════════
   HELPERS — build comment / reply HTML instantly
   ════════════════════════════════════════════ */
function nowLabel() {
    var d = new Date();
    var mo = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][d.getMonth()];
    var dd = String(d.getDate()).padStart(2,'0');
    var yr = d.getFullYear();
    var hh = d.getHours(), mm = String(d.getMinutes()).padStart(2,'0');
    var ampm = hh >= 12 ? 'PM' : 'AM';
    hh = hh % 12 || 12;
    return mo + ' ' + dd + ', ' + yr + ' · ' + String(hh).padStart(2,'0') + ':' + mm + ' ' + ampm;
}

function nowDateOnly() {
    var d = new Date();
    var mo = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][d.getMonth()];
    var dd = String(d.getDate()).padStart(2,'0');
    var yr = d.getFullYear();
    return mo + ' ' + dd + ', ' + yr;
}

function makeCommentHTML(text) {
    var initial = CUR_NAME ? CUR_NAME.charAt(0).toUpperCase() : 'U';
    var name    = CUR_NAME || 'You';
    var id      = 'tmp-' + Date.now();
    var avInner = CUR_PHOTO
        ? '<img src="' + CTX + '/' + CUR_PHOTO + '" alt="' + escHtml(name) + '" onerror="this.parentElement.innerHTML=\'' + escHtml(initial) + '\'">'
        : escHtml(initial);
    return '<div class="cmt-item" id="cmt-' + id + '">' +
        '<div class="cmt-av">' + avInner + '</div>' +
        '<div style="flex:1;">' +
            '<div class="cmt-bubble">' +
                '<div class="cmt-name">' + escHtml(name) + '</div>' +
                '<div class="cmt-date-line">' + nowDateOnly() + '</div>' +
                '<div class="cmt-text">' + escHtml(text) + '</div>' +
                '<div class="cmt-footer">' +
                    '<button class="cmt-action" disabled><i class="fa-regular fa-heart"></i><span class="clc">0</span></button>' +
                    '<button class="cmt-action" disabled><i class="fa-regular fa-comment"></i> Reply</button>' +
                '</div>' +
            '</div>' +
            '<div class="replies-list" id="replies-' + id + '"></div>' +
        '</div>' +
    '</div>';
}

function makeReplyHTML(text) {
    var initial = CUR_NAME ? CUR_NAME.charAt(0).toUpperCase() : 'U';
    var name    = CUR_NAME || 'You';
    var avInner = CUR_PHOTO
        ? '<img src="' + CTX + '/' + CUR_PHOTO + '" alt="' + escHtml(name) + '" onerror="this.parentElement.innerHTML=\'' + escHtml(initial) + '\'">'
        : escHtml(initial);
    return '<div class="reply-item">' +
        '<div class="reply-av">' + avInner + '</div>' +
        '<div style="flex:1;">' +
            '<div class="reply-bubble">' +
                '<div class="reply-name">' + escHtml(name) + '</div>' +
                '<div class="reply-date-line">' + nowDateOnly() + '</div>' +
                '<div class="reply-text">' + escHtml(text) + '</div>' +
                '<div class="reply-footer">' +
                    '<button class="reply-action" disabled><i class="fa-regular fa-heart"></i><span class="clc">0</span></button>' +
                    '<button class="reply-action" disabled><i class="fa-regular fa-comment"></i> Reply</button>' +
                '</div>' +
            '</div>' +
        '</div>' +
    '</div>';
}

function escHtml(s) {
    return String(s)
        .replace(/&/g,'&amp;').replace(/</g,'&lt;')
        .replace(/>/g,'&gt;').replace(/"/g,'&quot;');
}

function updateCmtCount(delta) {
    var pill  = document.getElementById('cmtPill');
    var badge = document.getElementById('cmtCountBadge');
    var head  = document.querySelector('.comments-heading');
    var cur   = parseInt((pill ? pill.textContent : '0') || '0', 10);
    var next  = cur + delta;
    if (pill)  pill.textContent  = next;
    if (badge) badge.textContent = next;
    if (head) {
        // update the text node that shows "N Comments"
        head.childNodes.forEach(function(n){
            if (n.nodeType === 3 && n.textContent.match(/\d/)) {
                n.textContent = ' ' + next + ' Comments ';
            }
        });
    }
}

/* ════════════════════════════════════════════
   POST COMMENT
   ════════════════════════════════════════════ */
function postComment(){
    var inp = document.getElementById('cmtInput');
    if (!inp || !inp.value.trim()) { showToast('Please write a comment first.'); return; }
    var txt = inp.value.trim();
    inp.disabled = true;

    fetch(CTX+'/interact/comment', {
        method: 'POST',
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: 'contentId='+BLOGID+'&contentType=blog&comment='+encodeURIComponent(txt)
    })
    .then(function(r){ return r.text(); })
    .then(function(res){
        var r = res.trim();
        if (r === 'success') {
            inp.value = '';
            // Remove "no comments" placeholder if present
            var noCmt = document.querySelector('.no-cmt');
            if (noCmt) noCmt.remove();
            // Append new comment to list
            var list = document.getElementById('cmtList');
            if (list) {
                var div = document.createElement('div');
                div.innerHTML = makeCommentHTML(txt);
                list.appendChild(div.firstChild);
            }
            updateCmtCount(1);
            showToast('✅ Comment posted!');
        } else if (r === 'login_required') {
            showToast('Please login to comment.');
        } else {
            showToast('Could not post comment. Try again.');
        }
    })
    .catch(function(){ showToast('Network error. Please try again.'); })
    .finally(function(){ inp.disabled = false; });
}

/* ════════════════════════════════════════════
   POST REPLY
   ════════════════════════════════════════════ */
function postReply(parentCommentId, domId){
    var inp = document.getElementById('replyInput-'+domId);
    if (!inp || !inp.value.trim()) { showToast('Please write a reply first.'); return; }
    var txt = inp.value.trim();
    inp.disabled = true;

    fetch(CTX+'/interact/comment', {
        method: 'POST',
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: 'contentId='+BLOGID+'&contentType=blog&comment='+encodeURIComponent(txt)+'&parentId='+parentCommentId
    })
    .then(function(r){ return r.text(); })
    .then(function(res){
        var r = res.trim();
        if (r === 'success') {
            inp.value = '';
            // Find replies-list under this comment (always exists now)
            var repliesContainer = document.getElementById('replies-'+domId);
            if (!repliesContainer) {
                repliesContainer = document.createElement('div');
                repliesContainer.className = 'replies-list';
                repliesContainer.id = 'replies-' + domId;
                var cmtItem = document.getElementById('cmt-'+domId);
                if (cmtItem) {
                    var inner = cmtItem.querySelector('[style="flex:1;"]') || cmtItem.lastElementChild;
                    if (inner) inner.appendChild(repliesContainer);
                }
            }
            if (repliesContainer) {
                var div = document.createElement('div');
                div.innerHTML = makeReplyHTML(txt);
                repliesContainer.appendChild(div.firstChild);
            }
            // Close reply box
            var box = document.getElementById('reply-'+domId);
            if (box) box.classList.remove('open');
            updateCmtCount(1);   // ← count replies in the total
            showToast('✅ Reply posted!');
        } else if (r === 'login_required') {
            showToast('Please login to reply.');
        } else {
            showToast('Could not post reply. Please try again.');
        }
    })
    .catch(function(){ showToast('Network error. Please try again.'); })
    .finally(function(){ inp.disabled = false; });
}

/* ════════════════════════════════════════════
   SHARE SHEET
   ════════════════════════════════════════════ */
function openShare() {
    var url = window.location.href;
    var title = encodeURIComponent('${blog.title}');
    var encodedUrl = encodeURIComponent(url);
    document.getElementById('shareLinkText').textContent = url;
    document.getElementById('waShare').href = 'https://wa.me/?text=' + title + '%20' + encodedUrl;
    document.getElementById('twitterShare').href = 'https://twitter.com/intent/tweet?text=' + title + '&url=' + encodedUrl;
    document.getElementById('fbShare').href = 'https://www.facebook.com/sharer/sharer.php?u=' + encodedUrl;
    document.getElementById('emailShare').href = 'mailto:?subject=' + title + '&body=Check%20out%20this%20blog:%20' + encodedUrl;
    document.getElementById('shareOverlay').classList.add('open');
    document.body.style.overflow = 'hidden';
}
function closeShare() {
    document.getElementById('shareOverlay').classList.remove('open');
    document.body.style.overflow = '';
}
function closeShareOutside(e) {
    if (e.target.id === 'shareOverlay') closeShare();
}
function doShare(platform) {
    // href already set in openShare(), just close on click
    setTimeout(closeShare, 300);
}
function copyShareLink() {
    var url = window.location.href;
    navigator.clipboard.writeText(url)
    .then(function(){ showToast('🔗 Link copied!'); })
    .catch(function(){ showToast('Could not copy.'); });
}
function scrollToComments(){
    var el=document.getElementById('commentsSection');
    if(el) el.scrollIntoView({behavior:'smooth',block:'start'});
}

/* Toast */
function showToast(msg){
    var t=document.getElementById('toast');
    t.textContent=msg; t.classList.add('show');
    setTimeout(function(){t.classList.remove('show');},3000);
}

/* Init */
window.addEventListener('load',calcSlider);
window.addEventListener('resize',function(){sliderPos=0;calcSlider();});
</script>
</body>
</html>
