---
name: tasks
description: Interact with the Vikunja task management API using curl
---

# Tasks (Vikunja API)

This skill provides instructions for interacting with the Vikunja task management API via curl.

## API Base URL

```
http://tasks.lab/api/v1
```

## Authentication

All authenticated endpoints require a JWT bearer token via the `Authorization` header:

```bash
export VIJUNJA_TOKEN=<your-jwt-token>
export BASE_URL="http://tasks.lab/api/v1"
```

---

## Projects (Boards)

### List all projects

```bash
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" "$BASE_URL/projects?page=1&per_page=20" | jq '.'
```

Query params: `page`, `per_page`, `s` (search by title), `is_archived=true`, `expand=permissions`

### Get one project

```bash
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" "$BASE_URL/projects/1" | jq '.'
```

### Create a project

```bash
curl -s -X PUT -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"title":"My Project","description":"Project description","identifier":"MP"}' \
  "$BASE_URL/projects" | jq '.'
```

### Update a project

```bash
curl -s -X POST -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"title":"Updated Title"}' \
  "$BASE_URL/projects/1" | jq '.'
```

### Delete a project

```bash
curl -s -X DELETE -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/projects/1" | jq '.'
```

### Set project background

```bash
# Get current background
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" "$BASE_URL/projects/1/background" | jq '.'

# Set from Unsplash search
curl -s -X PUT -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"search":"nature"}' \
  "$BASE_URL/projects/1/backgrounds/unsplash" | jq '.'

# Set from uploaded image
curl -s -X PUT -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: multipart/form-data" \
  -F "background=@/path/to/image.png" \
  "$BASE_URL/projects/1/backgrounds/upload" | jq '.'
```

### Project team members

```bash
# List team members
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/projects/1/teams" | jq '.'

# Add team member
curl -s -X PUT -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"team_id":1}' \
  "$BASE_URL/projects/1/teams" | jq '.'

# Remove team member
curl -s -X DELETE -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/projects/1/teams/1" | jq '.'
```

### Project users (individual)

```bash
# List users
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/projects/1/users" | jq '.'

# Add user (permission: 0=Read, 1=Write, 2=Admin)
curl -s -X PUT -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"username":"john","permission":1}' \
  "$BASE_URL/projects/1/users" | jq '.'

# Update user permission
curl -s -X POST -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"permission":2}' \
  "$BASE_URL/projects/1/users/john" | jq '.'

# Remove user
curl -s -X DELETE -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/projects/1/users/john" | jq '.'
```

### Duplicate a project

```bash
curl -s -X PUT -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"parent_project_id":2}' \
  "$BASE_URL/projects/1/duplicate" | jq '.'
```

---

## Tasks (Cards)

### List all tasks

```bash
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/tasks?page=1&per_page=20&s=important&sort_by=due_date&order_by=asc&expand=subtasks,buckets&filter=due_date.is_empty:false" \
  "$BASE_URL/tasks" | jq '.'
```

Query params: `page`, `per_page`, `s` (search title), `sort_by`, `order_by`, `filter` (see filter docs), `filter_timezone`, `filter_include_nulls`, `expand=subtasks,buckets,reactions,comments`

### Get one task

```bash
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/tasks/1?expand=subtasks,buckets,comments" | jq '.'
```

### Create a task

```bash
curl -s -X PUT -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "title":"Fix login bug",
    "description":"The login page crashes on Safari",
    "project_id":1,
    "bucket_id":3,
    "priority":2,
    "due_date":"2026-05-15",
    "start_date":"2026-05-01",
    "end_date":"2026-05-20",
    "done":false,
    "percent_done":50,
    "hex_color":"#ff0000",
    "repeat_after":86400
  }' \
  "$BASE_URL/tasks" | jq '.'
```

### Update a task

```bash
curl -s -X POST -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"title":"Updated title","done":true,"priority":3}' \
  "$BASE_URL/tasks/1" | jq '.'
```

### Mark task as done

```bash
curl -s -X POST -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"done":true}' \
  "$BASE_URL/tasks/1" | jq '.'
```

### Delete a task

```bash
curl -s -X DELETE -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/tasks/1" | jq '.'
```

### Bulk update tasks

```bash
curl -s -X POST -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "task_ids":[1,2,3],
    "fields":["done","priority"],
    "values":{"done":true,"priority":1}
  }' \
  "$BASE_URL/tasks/bulk" | jq '.'
```

### Update task position

```bash
curl -s -X POST -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"task_id":1,"project_view_id":1,"position":0.5}' \
  "$BASE_URL/tasks/1/position" | jq '.'
```

### Move task to bucket

```bash
curl -s -X POST -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"bucket_id":5}' \
  "$BASE_URL/tasks/1" | jq '.'
```

---

## Task Assignees

```bash
# List assignees for a task
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/tasks/1/assignees" | jq '.'

# Add assignee
curl -s -X PUT -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"user_id":2}' \
  "$BASE_URL/tasks/1/assignees" | jq '.'

# Bulk assign to multiple tasks
curl -s -X POST -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"task_ids":[1,2,3],"assignees":[{"user_id":2}]}' \
  "$BASE_URL/tasks/1/assignees/bulk" | jq '.'

# Remove assignee
curl -s -X DELETE -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/tasks/1/assignees/2" | jq '.'
```

---

## Task Labels

```bash
# List labels on a task
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/tasks/1/labels" | jq '.'

# Add label to task
curl -s -X PUT -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"label_id":3}' \
  "$BASE_URL/tasks/1/labels" | jq '.'

# Bulk add labels to tasks
curl -s -X POST -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"task_ids":[1,2,3],"labels":[{"id":3}]}' \
  "$BASE_URL/tasks/1/labels/bulk" | jq '.'

# Remove label from task
curl -s -X DELETE -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/tasks/1/labels/3" | jq '.'
```

---

## Task Comments

```bash
# List comments on a task
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/tasks/1/comments?order_by=asc" | jq '.'

# Create a comment
curl -s -X PUT -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"comment":"Looks good to me!"}' \
  "$BASE_URL/tasks/1/comments" | jq '.'

# Get comment
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/tasks/1/comments/1" | jq '.'

# Update comment
curl -s -X POST -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"comment":"Updated comment text"}' \
  "$BASE_URL/tasks/1/comments/1" | jq '.'

# Delete comment
curl -s -X DELETE -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/tasks/1/comments/1" | jq '.'
```

---

## Task Attachments

```bash
# List attachments
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/tasks/1/attachments" | jq '.'

# Upload attachment
curl -s -X PUT -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: multipart/form-data" \
  -F "file=@/path/to/file.pdf" \
  "$BASE_URL/tasks/1/attachments" | jq '.'

# Download attachment
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/tasks/1/attachments/1" -o /path/to/output.pdf

# Delete attachment
curl -s -X DELETE -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/tasks/1/attachments/1" | jq '.'
```

---

## Task Relations (Dependent Tasks)

```bash
# List related tasks on a task
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/tasks/1/relations" | jq '.'

# Add related task (relation_kind: 0=blocks, 1=is_blocked_by, 2=relates, 3=duplicates, 4=is_duplicated_by)
curl -s -X PUT -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"other_task_id":5,"relation_kind":0}' \
  "$BASE_URL/tasks/1/relations" | jq '.'

# Remove relation
curl -s -X DELETE -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/tasks/1/relations/blocks/5" | jq '.'
```

---

## Task Reminders

```bash
# List reminders on a task
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/tasks/1" | jq '.reminders'
```

---

## Buckets (Kanban Columns)

```bash
# List buckets in a project view
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/projects/1/views/1/buckets" | jq '.'

# Create bucket
curl -s -X PUT -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"title":"In Progress","position":2,"limit":10}' \
  "$BASE_URL/projects/1/views/1/buckets" | jq '.'

# Update bucket
curl -s -X POST -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"title":"Doing","limit":20}' \
  "$BASE_URL/projects/1/views/1/buckets/3" | jq '.'

# Delete bucket
curl -s -X DELETE -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/projects/1/views/1/buckets/3" | jq '.'
```

---

## Labels (Global)

```bash
# List all labels
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/labels?s=bug&per_page=50" | jq '.'

# Create a label
curl -s -X PUT -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"title":"Bug","description":"Urgent issues","hex_color":"#ff0000"}' \
  "$BASE_URL/labels" | jq '.'

# Get one label
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/labels/1" | jq '.'

# Update a label
curl -s -X POST -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"title":"Critical Bug","hex_color":"#ff0000"}' \
  "$BASE_URL/labels/1" | jq '.'

# Delete a label
curl -s -X DELETE -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/labels/1" | jq '.'
```

---

## Saved Filters

```bash
# List saved filters
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/filters" | jq '.'

# Create a saved filter
curl -s -X PUT -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"title":"Overdue","description":"Tasks past due date","filters":{"and":[{"field":"due_date","op":"empty","value":false},{"field":"done","op":"is","value":false}]}}' \
  "$BASE_URL/filters" | jq '.'

# Get one filter
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/filters/1" | jq '.'

# Update a filter
curl -s -X POST -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"title":"Urgent Overdue"}' \
  "$BASE_URL/filters/1" | jq '.'

# Delete a filter
curl -s -X DELETE -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/filters/1" | jq '.'
```

---

## Webhooks

```bash
# List webhooks for a project
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/projects/1/webhooks" | jq '.'

# Create a webhook
curl -s -X PUT -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"url":"https://hooks.example.com/vikunja","events":["task.created","task.updated"]}' \
  "$BASE_URL/projects/1/webhooks" | jq '.'

# Get one webhook
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/projects/1/webhooks/1" | jq '.'

# Update a webhook
curl -s -X POST -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"url":"https://hooks.example.com/updated"}' \
  "$BASE_URL/projects/1/webhooks/1" | jq '.'

# Delete a webhook
curl -s -X DELETE -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/projects/1/webhooks/1" | jq '.'
```

---

## Teams

```bash
# List all teams
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/teams" | jq '.'

# Create a team
curl -s -X PUT -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"title":"Engineering","description":"Dev team"}' \
  "$BASE_URL/teams" | jq '.'

# Get one team
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/teams/1" | jq '.'

# Update a team
curl -s -X POST -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"title":"Engineering Team"}' \
  "$BASE_URL/teams/1" | jq '.'

# Delete a team
curl -s -X DELETE -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/teams/1" | jq '.'

# List team members
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/teams/1/members" | jq '.'

# Add team member
curl -s -X PUT -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"username":"john","admin":false}' \
  "$BASE_URL/teams/1/members" | jq '.'

# Promote member to admin
curl -s -X PUT -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/teams/1/members/john/admin" | jq '.'

# Demote admin to member
curl -s -X DELETE -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/teams/1/members/john/admin" | jq '.'

# Remove member
curl -s -X DELETE -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/teams/1/members/john" | jq '.'
```

---

## Tasks on Project (Scoped to Project)

```bash
# List tasks on a specific project
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/projects/1/tasks?expand=buckets" | jq '.'
```

---

## Tasks in Project View (Scoped to Kanban View)

```bash
# List tasks in a specific project view
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/projects/1/views/1/tasks" | jq '.'
```

---

## User Management

```bash
# Get current user
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/user" | jq '.'

# List all users (admin)
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/users" | jq '.'

# Update user settings (general)
curl -s -X POST -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"username":"newname","email":"new@example.com"}' \
  "$BASE_URL/user/settings/general" | jq '.'

# Change email
curl -s -X POST -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"email":"new@example.com"}' \
  "$BASE_URL/user/settings/email" | jq '.'

# Change password
curl -s -X POST -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"password":"newpass123"}' \
  "$BASE_URL/user/password" | jq '.'

# List available timezones
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/user/timezones" | jq '.'
```

---

## API Tokens

```bash
# List tokens
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/tokens" | jq '.'

# Create a token (scoped permissions)
curl -s -X PUT -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"title":"CI/CD Bot","expires_at":"2027-01-01","permissions":{"tasks":["read_all","update"]}}' \
  "$BASE_URL/tokens" | jq '.'

# Get token (token value only shown on creation)
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/tokens/1" | jq '.'

# Revoke token
curl -s -X DELETE -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/tokens/1" | jq '.'
```

---

## Notifications

```bash
# List notifications
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/notifications" | jq '.'

# Get one notification
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/notifications/1" | jq '.'

# Mark as read/unread
curl -s -X POST -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"read":true}' \
  "$BASE_URL/notifications/1" | jq '.'

# Delete notification
curl -s -X DELETE -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/notifications/1" | jq '.'
```

---

## Subscriptions

```bash
# Subscribe to notifications for an entity
curl -s -X PUT -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/subscriptions/task/1" | jq '.'

# Unsubscribe
curl -s -X DELETE -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/subscriptions/task/1" | jq '.'

# Get subscriptions
curl -s -H "Authorization: Bearer $VIJUNJA_TOKEN" \
  "$BASE_URL/subscriptions/task/1" | jq '.'
```

---

## Model Reference

### Task
```json
{
  "id": 1,
  "title": "Task title",
  "description": "Description text",
  "project_id": 1,
  "bucket_id": 3,
  "done": false,
  "done_at": "2026-05-15T10:00:00Z",
  "due_date": "2026-05-15",
  "start_date": "2026-05-01",
  "end_date": "2026-05-20",
  "priority": 2,
  "percent_done": 0,
  "hex_color": "#ff0000",
  "position": 1,
  "repeat_after": 86400,
  "repeat_mode": 0,
  "index": 5,
  "identifier": "PROJ-5",
  "is_favorite": false,
  "created": "2026-04-29T10:00:00Z",
  "updated": "2026-04-29T12:00:00Z",
  "assignees": [{"id":1,"username":"john"}],
  "labels": [{"id":1,"title":"Bug","hex_color":"#ff0000"}],
  "attachments": [],
  "comments": [],
  "related_tasks": {},
  "reactions": {},
  "reminders": []
}
```

### Project
```json
{
  "id": 1,
  "title": "Project title",
  "description": "Project description",
  "identifier": "PROJ",
  "hex_color": "#007bff",
  "is_archived": false,
  "is_favorite": true,
  "parent_project_id": null,
  "position": 1,
  "created": "2026-04-29T10:00:00Z",
  "updated": "2026-04-29T12:00:00Z",
  "owner": {"id":1,"username":"john"},
  "max_permission": 2,
  "views": []
}
```

### Bucket
```json
{
  "id": 1,
  "title": "To Do",
  "project_view_id": 1,
  "position": 1,
  "limit": null,
  "count": 5,
  "created": "2026-04-29T10:00:00Z",
  "updated": "2026-04-29T12:00:00Z",
  "created_by": {"id":1,"username":"john"},
  "tasks": []
}
```

### Label
```json
{
  "id": 1,
  "title": "Bug",
  "description": "Urgent issues",
  "hex_color": "#ff0000",
  "created": "2026-04-29T10:00:00Z",
  "updated": "2026-04-29T12:00:00Z",
  "created_by": {"id":1,"username":"john"}
}
```

### TaskComment
```json
{
  "id": 1,
  "comment": "Nice work!",
  "author": {"id":1,"username":"john"},
  "created": "2026-04-29T10:00:00Z",
  "updated": "2026-04-29T12:00:00Z",
  "reactions": {}
}
```

---

## Guidelines

- **Use `expand=subtasks,buckets`** to get nested data in task queries (can combine multiple values)
- **Use `expand=permissions`** on projects to see your access level
- **Use `-o json`** or `jq '.'` for structured, parsable output
- **Use `filter` param** for complex queries — see https://vikunja.io/docs/filters for filter syntax
- **Use `sort_by=due_date`** with **`order_by=asc`/`desc`** for task sorting
- **PUT** creates resources (projects, tasks, labels, buckets, filters, webhooks, team members)
- **POST** updates resources (except for position and mark-read endpoints)
- **DELETE** removes resources
- **Authorization header**: always use `Authorization: Bearer <token>`
- **Response headers** include `x-pagination-total-pages`, `x-pagination-result-count`, and `x-max-permission`
- **Permissions**: 0=Read Only, 1=Read & Write, 2=Admin
