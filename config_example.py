# Copy this file to config.py and fill in your own values.
# config.py is in .gitignore - never commit it.
DB = dict(host="localhost", port=5432, dbname="prison_db",
          user="postgres", password="YOUR_PASSWORD")

# Any long random text (needed for flash messages).
SECRET_KEY = "change-this-to-any-long-random-text"