<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>The Blog Hub</title>

    <link href="https://fonts.googleapis.com/css2?family=Merriweather:wght@400;700;900&display=swap" rel="stylesheet">

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Merriweather', serif;
        }

        body {
            height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            background: linear-gradient(135deg, #e6edf5, #dbe5f1);
            position: relative;
            overflow: hidden;
            text-align: center;
        }

        /* Subtle background glow */
        body::before {
            content: "";
            position: absolute;
            width: 700px;
            height: 700px;
            background: radial-gradient(circle, rgba(59,130,246,0.12), transparent 70%);
            top: -250px;
            left: -200px;
        }

        .card {
            position: relative;
            padding: 90px 100px; /* Thoda padding adjust kiya buttons ke liye */
            border-radius: 28px;
            background: linear-gradient(135deg, #ffffff, #e0f2fe);
            backdrop-filter: blur(14px);
            border: 1px solid rgba(59, 130, 246, 0.15);
            box-shadow: 0 30px 70px rgba(15, 23, 42, 0.10);
            animation: fadeIn 1.5s ease;
            z-index: 1;
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(40px); }
            to { opacity: 1; transform: translateY(0); }
        }

        h1 {
            font-size: 110px;
            font-weight: 900;
            color: #0f172a;
            letter-spacing: 2px;
            margin-bottom: 40px;
        }

        .button-group {
            margin-top: 60px;
            display: flex;
            gap: 20px;
            justify-content: center;
        }

        .btn {
            padding: 16px 45px;
            font-size: 18px;
            text-decoration: none;
            border-radius: 50px;
            transition: all 0.3s ease;
            display: inline-block;
        }

        /* Primary Explore Button */
        .explore-btn {
            color: white;
            background: linear-gradient(90deg, #3b82f6, #2563eb);
            box-shadow: 0 12px 30px rgba(59, 130, 246, 0.35);
        }

        .explore-btn:hover {
            transform: translateY(-6px);
            box-shadow: 0 18px 40px rgba(37, 99, 235, 0.45);
        }

        /* Secondary Login/Register Buttons */
        .auth-btn {
            color: #1e40af;
            background: rgba(255, 255, 255, 0.8);
            border: 1px solid rgba(59, 130, 246, 0.3);
            box-shadow: 0 8px 20px rgba(15, 23, 42, 0.05);
        }

        .auth-btn:hover {
            background: #ffffff;
            transform: translateY(-4px);
            box-shadow: 0 12px 25px rgba(59, 130, 246, 0.15);
        }

    </style>
</head>
<body>

<div class="card">
    <h1>The Blog Hub</h1>
    
    <div class="button-group">
        <a href="${pageContext.request.contextPath}/home" class="btn explore-btn">Explore Now</a>
        
        
    </div>
</div>

</body>
</html>