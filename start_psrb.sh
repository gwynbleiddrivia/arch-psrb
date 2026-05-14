#docker-composo!/bin/bash

# 1. Guard Clause: Ensure an argument is provided
if [ -z "$1" ]; then
  echo "Error: No kata name provided."
  echo "Usage: ./start_dev.sh <project-name>"
  echo "Example: ./start_dev.sh kata-may-14"
  exit 1
fi

# 2. Define Variables
PROJECT_NAME=$1
PROJECT_DIR="$HOME/Projects/$PROJECT_NAME"
TEMPLATE_DIR="$HOME/Projects/kata-template"
# Replace hyphens with underscores for a clean tmux session name
SESSION="kata_${PROJECT_NAME//-/_}"



######SWEEP_THE_PORTS#####
echo "🧹 Sweeping ports to prevent collisions..."
termux kill-server
# Kills Vite (5173), Spring Boot (8080), and Postgres (5432/5433)
fuser -k 5173/tcp >/dev/null 2>&1 || true
fuser -k 8080/tcp >/dev/null 2>&1 || true
fuser -k 5005/tcp >/dev/null 2>&1 || true
fuser -k 5432/tcp >/dev/null 2>&1 || true
echo "✨ Ports cleared."




##############------------------###########################-----######
##############------------------###########################-----######
##############------------------###########################-----######
##############------------------###########################-----######

if [ ! -d "$PROJECT_DIR" ]; then
  echo "Initializing new PSRB environment at $PROJECT_DIR..."
  mkdir -p "$PROJECT_DIR/backend" "$PROJECT_DIR/frontend"

  # --- GENESIS CORE ---
  


  echo "1. Generating .env and .gitignore..."
  cat <<EOF > "$PROJECT_DIR/.env"
DB_NAME=blogdb
DB_USER=hoodie
DB_PASSWORD=supersecretpassword
VITE_API_URL=http://localhost:8080
FIREBASE_CONFIG_PATH=/app/firebase-service-account.json
# Add your Firebase Web App keys here
EOF

  cat <<EOF > "$PROJECT_DIR/.gitignore"
.env
target/
node_modules/
dist/
*.jar
firebase-service-account.json
EOF

  echo "2. Fetching Spring Boot (Backend)..."
  # Added -f to fail fast and -L to follow redirects.
  # Using a slightly more generic versioning to avoid 400 errors.
  curl -fL https://start.spring.io/starter.tgz \
    -d dependencies=web,data-jpa,postgresql,validation,lombok,security \
    -d type=maven-project \
    -d javaVersion=17 \
    -d artifactId=backend \
    -d name=backend \
    -d groupId=com.hoodie | tar -xzvf - -C "$PROJECT_DIR/backend"

  # Only attempt injection if pom.xml actually exists
  if [ -f "$PROJECT_DIR/backend/pom.xml" ]; then
    echo "3. Injecting Firebase Admin SDK..."
    sed -i '/<\/dependencies>/i \
\t\t<dependency>\n\t\t\t<groupId>com.google.firebase</groupId>\n\t\t\t<artifactId>firebase-admin</artifactId>\n\t\t\t<version>9.2.0</version>\n\t\t</dependency>\n' "$PROJECT_DIR/backend/pom.xml"
  else
    echo "Error: Backend scaffold failed. Check your internet or curl parameters."
    exit 1
  fi

  echo "Scaffolding complete."

#############------------------###########################-----######
##############------------------###########################-----######
##############------------------###########################-----######
##############------------------###########################-----######
else
  echo "Directory $PROJECT_DIR already exists. Booting existing environment..."
fi

cd "$PROJECT_DIR"
git init > /dev/null 2>&1


# 4. Tmux Session Management
# Check if the session already exists to avoid crashing
tmux has-session -t $SESSION 2>/dev/null




if [ $? != 0 ]; then
  tmux new-session -d -s "$SESSION"
  # Window 2: Infrastructure (The Waiting Game)
  tmux rename-window -t "$SESSION:0" -n 'Infra'
  tmux send-keys -t "$SESSION:0" "cd $PROJECT_DIR" C-m
  tmux send-keys -t "$SESSION:0" "clear" C-m
  tmux send-keys -t "$SESSION:0" "'==================================================='" C-m
  tmux send-keys -t "$SESSION:0" "echo '⚠️  WAIT FOR THE FRONTEND PANE TO FINISH INSTALLING!'" C-m
  tmux send-keys -t "$SESSION:0" "'==================================================='" C-m
  tmux send-keys -t "$SESSION:0" "echo 'Once the ReactFrontend pane is done, run this:'" C-m
  tmux send-keys -t "$SESSION:0" "docker ps -q | xargs -r docker stop ; cp $TEMPLATE_DIR/frontend/Dockerfile ./frontend/ && cp $TEMPLATE_DIR/backend/Dockerfile ./backend/ && cp $TEMPLATE_DIR/docker-compose.yml ./ && docker compose up --build -d"
  # Split the Infra window
  tmux split-window -h -t "$SESSION:0"
  tmux send-keys -t "$SESSION:0.1" "cd $PROJECT_DIR && git status" C-m
 


  # Window 1: Frontend (The Manual Override)
  tmux new-window -t "$SESSION:1" -n 'ReactFrontend'
  # We send the command, but we DO NOT run the dev server here. It just installs.
tmux send-keys -t "$SESSION:1" "cd $PROJECT_DIR && npx --yes create-vite@latest frontend --template react && cd frontend && npm install && npm install axios firebase && npm install -D tailwindcss @tailwindcss/vite" C-m



  # Window 0: Backend
  tmux new-window -t "$SESSION:2" -n 'SpringBackend'
  tmux send-keys -t "$SESSION:2" "cd $PROJECT_DIR/backend" C-m




 #LOGS FRONTEND
  tmux new-window -t "$SESSION:3" -n 'LOGS FRONTEND'
  tmux send-keys -t "$SESSION:3" "docker compose logs -f frontend" C-m
  tmux split-window -v -t "$SESSION:3"
  tmux send-keys -t "$SESSION:3.1" "watch docker ps" C-m

   
 #LOGS BACKEND
  tmux new-window -t "$SESSION:4" -n 'LOGS BACKEND'
  tmux send-keys -t "$SESSION:4" "docker compose logs -f backend" C-m
  tmux split-window -v -t "$SESSION:4"
  tmux send-keys -t "$SESSION:4.1" "watch docker ps" C-m

   
 #CONTEXT SNAPSHOT
  tmux new-window -t "$SESSION:5" -n 'CONTEXT SNAPSHOT'
  tmux send-keys -t "$SESSION:5" "cat docker-compose.yml >> codebase_snapshot.txt" C-m
  tmux send-keys -t "$SESSION:5" "cat backend/pom.xml >> codebase_snapshot.txt" C-m
  tmux send-keys -t "$SESSION:5" "cat frontend/package.json >> codebase_snapshot.txt" C-m
  tmux send-keys -t "$SESSION:5" "cat frontend/vite.config.js >> codebase_snapshot.txt" C-m



fi


# Attach to the session
tmux attach-session -t "$SESSION:1"
