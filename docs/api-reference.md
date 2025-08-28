

# API Reference

## Authentication
- **Endpoint**: `/api/auth/login`
- **Method**: POST
- **Body**:
  ```json
  {
    "email": "user@example.com",
    "password": "password"
  }
  ```
- **Response**:
  ```json
  {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "user": {
      "id": 1,
      "email": "user@example.com"
    }
  }
  ```

## Leaderboards
- **Endpoint**: `/api/leaderboard`
- **Method**: GET
- **Response**:
  ```json
  [
    {
      "id": 1,
      "user_id": 1,
      "score": 1000
    },
    {
      "id": 2,
      "user_id": 2,
      "score": 950
    }
  ]
  ```

