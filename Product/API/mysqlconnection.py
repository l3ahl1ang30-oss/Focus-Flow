from flask import Flask, jsonify, request
import mysql.connector
from mysql.connector import Error
from dotenv import load_dotenv
from werkzeug.security import generate_password_hash, check_password_hash
import os
import locale
from flask_sqlalchemy import SQLAlchemy
from datetime import datetime, timedelta

locale.setlocale(locale.LC_TIME, "en_US.UTF-8")

# load variables from .env file
load_dotenv()

app = Flask(__name__)

# configuring the data base
db_config = {
    'user': os.getenv('DB_USER'),
    'password': os.getenv('DB_PASSWORD'),
    'host': os.getenv('DB_HOST'),
    'database': os.getenv('DB_NAME')
}

def get_db_connection():
    return mysql.connector.connect(**db_config)

app.config['SQLALCHEMY_DATABASE_URI'] = 'mysql+mysqlconnector://root:root@localhost/focusflowdb'

db = SQLAlchemy(app)

class Task(db.Model):
    __tablename__ = 'tasks'

    task_ID = db.Column(db.Integer, primary_key=True)
    Title = db.Column(db.String(255), nullable=False)
    Description = db.Column(db.Text, nullable=True)
    Date = db.Column(db.Date, nullable=False)
    IsCompleted = db.Column(db.Boolean, default=False)
    user_ID = db.Column(db.Integer, nullable=False)


@app.route('/')
def hello_world():
    return 'Hello, World!'


@app.route('/create_user', methods=['POST'])
def create_user():
    try:
        data = request.json # extract JSON from request
        username = data.get('Username')
        email = data.get('Email')
        password = data.get('Password')

        if not username or not email or not password:
            return jsonify({'message': 'All fields are required'}), 400

        # hashes the password
        hashed_password = generate_password_hash(password, method='pbkdf2:sha256', salt_length=16)

        # insert the information into the db
        connection = get_db_connection()
        cursor = connection.cursor()
        insert_query = "INSERT INTO Users (Username, Email, Password) VALUES (%s, %s, %s)"
        cursor.execute(insert_query, (username, email, hashed_password))
        connection.commit()

        user_id = cursor.lastrowid  # get the generated user ID
        return jsonify({'message': 'User created successfully', 'user_ID': user_id}), 201

    except mysql.connector.Error as err:
        return jsonify({'message': f'Failed to create user: {err}'}), 500

    finally:
        if 'connection' in locals() and connection.is_connected():
            cursor.close()
            connection.close()


@app.route('/login', methods=['POST'])
def login():
    data = request.json  # extract JSON from request
    email = data.get('Email')  
    password = data.get('Password')  

    # database connection 
    connection = get_db_connection()
    cursor = connection.cursor(dictionary=True)  # get column names

    # check if the user already exists in the database using their email
    cursor.execute("SELECT * FROM Users WHERE Email = %s", (email,))
    user = cursor.fetchone() 

    if user:
        
        if check_password_hash(user['Password'], password): 
            return jsonify({"message": "Login successful!"}), 200  
        else:
            return jsonify({"message": "Invalid password"}), 401  
    else:
        return jsonify({"message": "User not found"}), 404 


@app.route('/create_task', methods=['POST'])
def create_task():
    try:
    
        data = request.json

        
        title = data.get('Title')  
        description = data.get('Description')  
        date = data.get('Date')  
        user_id = data.get('user_ID')  
        is_completed = data.get('isCompleted') 

        # required fields
        if not title or not user_id:
            return jsonify({'message': 'Missing required fields'}), 400  # Error if required fields are missing

   
        connection = mysql.connector.connect(
            host='localhost', 
            user='root',
            password='root',
            database='focusflowdb'
        )
        cursor = connection.cursor()

        # SQL query 
        insert_task_query = """
        INSERT INTO tasks (Title, Description, Date, user_ID, IsCompleted)
        VALUES (%s, %s, %s, %s, %s)
        """

        cursor.execute(insert_task_query, (title, description, date, user_id, is_completed))


        connection.commit()

        # get task_ID
        task_id = cursor.lastrowid


        return jsonify({'message': 'Task created successfully', 'task_ID': task_id}), 201

    except mysql.connector.Error as err:
        # Handle database errors
        print(f"Failed to create task: {err}")  # Log the error
        return jsonify({'message': f'Failed to create task: {err}'}), 500  

    finally:

        if 'connection' in locals() and connection.is_connected():
            cursor.close()
            connection.close()

@app.route('/list_tasks', methods=['GET'])
def list_tasks():
    try:

        date = request.args.get('date') 
        user_id = request.args.get('user_ID')

        if not date or not user_id:
            return jsonify({'message': 'Missing required parameters'}), 400

  
        connection = get_db_connection()
        cursor = connection.cursor(dictionary=True)


        query = "SELECT * FROM tasks WHERE DATE(Date) = %s AND user_ID = %s"
        cursor.execute(query, (date, user_id))

        tasks = cursor.fetchall()
        return jsonify({'tasks': tasks}), 200

    except mysql.connector.Error as err:
        return jsonify({'message': f'Failed to fetch tasks: {err}'}), 500

    finally:
        if 'connection' in locals() and connection.is_connected():
            cursor.close()
            connection.close()

@app.route('/update_task_status', methods=['PUT'])
def update_task_status():
    try:

        data = request.get_json()
        print("Received payload:", data) 

        task_id = data.get('task_ID')
        is_completed = data.get('IsCompleted')


        print("Parsed task_ID:", task_id)
        print("Parsed IsCompleted:", is_completed)

        if task_id is None or is_completed is None:
            return jsonify({'message': 'Invalid request data'}), 400


        connection = mysql.connector.connect(
            host='localhost',
            user='root',
            password='root',
            database='focusflowdb'
        )
        cursor = connection.cursor()


        query = "UPDATE tasks SET IsCompleted = %s WHERE task_id = %s"
        cursor.execute(query, (is_completed, task_id))
        connection.commit()

        return jsonify({'message': 'Task status updated successfully'}), 200

    except mysql.connector.Error as err:
        return jsonify({'message': f'Failed to update task: {err}'}), 500

    finally:
        if 'connection' in locals() and connection.is_connected():
            cursor.close()
            connection.close()


@app.route('/delete_task', methods=['DELETE'])
def delete_task():
    try:

        task_id = request.args.get('task_ID')
        if not task_id:
            return jsonify({'error': 'Task ID is required'}), 400

        # find the task in the database
        task = Task.query.get(task_id)
        if not task:
            return jsonify({'error': 'Task not found'}), 404

        # delete the task from the database
        db.session.delete(task)
        db.session.commit()

        return jsonify({'message': 'Task deleted successfully'}), 200
    except Exception as e:
        print(f"Error deleting task: {e}")
        return jsonify({'error': 'Internal server error'}), 500
    
@app.route('/update_task_details', methods=['PUT'])
def update_task_details():
    try:

        data = request.get_json()
        task_id = data.get('task_ID')
        title = data.get('Title')
        description = data.get('Description')
        date_str = data.get('Date')

        # input validation
        if not task_id or not title or not date_str:
            return jsonify({'message': 'Invalid request data'}), 400


        connection = mysql.connector.connect(
            host='localhost',
            user='root',
            password='root',
            database='focusflowdb'
        )
        cursor = connection.cursor()

    
        query = """
        UPDATE tasks
        SET Title = %s, Description = %s, Date = %s
        WHERE task_id = %s
        """
        cursor.execute(query, (title, description, date_str, task_id))
        connection.commit()

        return jsonify({'message': 'Task details updated successfully'}), 200

    except mysql.connector.Error as err:
        return jsonify({'message': f'Failed to update task: {err}'}), 500

    finally:
        if 'connection' in locals() and connection.is_connected():
            cursor.close()
            connection.close()


@app.route('/create_reminder', methods=['POST'])
def create_reminder():
    try:
     
        data = request.json

        title = data.get('Title')
        description = data.get('Description')
        date = data.get('Date')
        notified_date = data.get('NotifiedDate')
        user_id = data.get('user_ID')

        if not title or not date or not user_id:
            return jsonify({'message': 'Missing required fields'}), 400

        connection = get_db_connection()
        cursor = connection.cursor()

        insert_query = """
        INSERT INTO reminders (Title, Description, Date, NotifiedDate, user_ID)
        VALUES (%s, %s, %s, %s, %s)
        """
        cursor.execute(insert_query, (title, description, date, notified_date, user_id))
        connection.commit()

        reminder_id = cursor.lastrowid 
        return jsonify({'message': 'Reminder created successfully', 'reminder_ID': reminder_id}), 201

    except mysql.connector.Error as err:
        return jsonify({'message': f'Failed to create reminder: {err}'}), 500

    finally:
        if 'connection' in locals() and connection.is_connected():
            cursor.close()
            connection.close()

@app.route('/list_reminders', methods=['GET'])
def list_reminders():
    date = request.args.get('date')  
    user_id = request.args.get('user_ID')

    if not date or not user_id:
        return jsonify({'message': 'Missing required parameters'}), 400

    try:
        connection = get_db_connection()
        cursor = connection.cursor(dictionary=True)

        query = """
            SELECT reminder_ID AS id, Title AS title, Date AS date, NotifiedDate AS alertTime
            FROM reminders
            WHERE DATE(Date) = %s AND user_ID = %s
        """
        cursor.execute(query, (date, user_id))
        reminders = cursor.fetchall()

        # convert datetime
        for reminder in reminders:
            reminder['date'] = reminder['date'].strftime('%Y-%m-%d %H:%M:%S')
            if reminder['alertTime']:
                reminder['alertTime'] = reminder['alertTime'].strftime('%Y-%m-%d %H:%M:%S')

        return jsonify(reminders), 200

    except Exception as e:
        return jsonify({'message': f'Error: {str(e)}'}), 500

    finally:
        if 'connection' in locals() and connection.is_connected():
            cursor.close()
            connection.close()

@app.route('/update_reminder_details', methods=['PUT'])
def update_reminder():
    print("Update reminder route called")
    try:

        data = request.get_json()
        reminder_id = data.get('id')
        title = data.get('title')
        date = data.get('date')
        alert_time = data.get('alertTime')


        print(f"Received data: id={reminder_id}, title={title}, date={date}, alert_time={alert_time}")


        if not reminder_id or not title or not date:
            return jsonify({'message': 'Invalid input, missing required fields'}), 400


        connection = mysql.connector.connect(
            host='localhost',
            user='root',
            password='root',
            database='focusflowdb'
        )
        cursor = connection.cursor()


        update_query = """
        UPDATE reminders
        SET Title = %s, Date = %s, NotifiedDate = %s
        WHERE reminder_ID = %s
        """
 
        print("Executing query:", update_query % (title, date, alert_time, reminder_id))


        cursor.execute(update_query, (title, date, alert_time, reminder_id))
        connection.commit()

        # check if reimder is updated
        if cursor.rowcount == 0:
            print("No rows updated. Check the ID.")
            return jsonify({'message': 'Reminder not found or no changes made'}), 404

        return jsonify({'message': 'Reminder updated successfully'}), 200

    except mysql.connector.Error as err:
        print(f"Database error: {err}")
        return jsonify({'message': f'Database error: {err}'}), 500

    finally:
        if 'connection' in locals() and connection.is_connected():
            cursor.close()
            connection.close()



@app.route('/delete_reminder', methods=['DELETE'])
def delete_reminder():
    try:
 
        data = request.get_json()
        reminder_id = data.get('id')

        if not reminder_id:
            return jsonify({'message': 'Invalid input, missing reminder ID'}), 400

        connection = mysql.connector.connect(
            host='localhost',
            user='root',
            password='root',
            database='focusflowdb'
        )
        cursor = connection.cursor()


        delete_query = "DELETE FROM reminders WHERE reminder_id = %s"
        cursor.execute(delete_query, (reminder_id,))
        connection.commit()

        # check if any rows were deleted
        if cursor.rowcount == 0:
            return jsonify({'message': 'Reminder not found'}), 404

        return jsonify({'message': 'Reminder deleted successfully'}), 200

    except mysql.connector.Error as err:
        return jsonify({'message': f'Database error: {err}'}), 500

    finally:
        if 'connection' in locals() and connection.is_connected():
            cursor.close()
            connection.close()

@app.route('/create_timeblock', methods=['POST'])
def create_timeblock():
    try:
 
        data = request.json
        title = data.get('Title')
        description = data.get('Description', '') 
        start_time = data.get('StartTime')
        end_time = data.get('EndTime')
        date = data.get('Date')  
        user_id = data.get('user_ID')

       
        if not title or not start_time or not end_time or not date or not user_id:
            return jsonify({"error": "Missing required fields"}), 400

       
        connection = get_db_connection()
        cursor = connection.cursor()

     
        sql = """
            INSERT INTO blocks (Title, Description, StartTime, EndTime, Date, user_ID)
            VALUES (%s, %s, %s, %s, %s, %s)
        """
        cursor.execute(sql, (title, description, start_time, end_time, date, user_id))
        connection.commit()


        return jsonify({"message": "Time block created successfully", "block_ID": cursor.lastrowid}), 201

    except Exception as e:
        return jsonify({"error": str(e)}), 500

    finally:
        cursor.close()
        connection.close()


@app.route('/list_timeblocks', methods=['GET'])
def list_timeblocks():
    try:

        user_id = request.args.get('user_ID')
        date = request.args.get('date')

        if not user_id or not date:
            return jsonify({"error": "Missing user_ID or date"}), 400

        connection = get_db_connection()
        cursor = connection.cursor(dictionary=True)

        sql = "SELECT * FROM blocks WHERE user_ID = %s AND Date = %s"
        cursor.execute(sql, (user_id, date))
        rows = cursor.fetchall()

        # convert rows to JSON-serializable format
        for row in rows:
            for key, value in row.items():
                if isinstance(value, timedelta):  # Check if the value is a timedelta
                    row[key] = str(value)  # Convert to string

        return jsonify({"timeBlocks": rows}), 200

    except Exception as e:
        return jsonify({"error": str(e)}), 500

    finally:

        if 'cursor' in locals() and cursor:
            cursor.close()
        if 'connection' in locals() and connection:
            connection.close()

@app.route('/update_time_block', methods=['PUT'])
def update_time_block():
    try:
        data = request.get_json()
        print(f"Received data for updating time block: {data}")

        block_id = data.get('id')
        title = data.get('title')
        description = data.get('description')
        start_time = data.get('start_time')
        end_time = data.get('end_time')
        date = data.get('date')

        print(f"Parsed data: id={block_id}, title={title}, description={description}, start_time={start_time}, end_time={end_time}, date={date}")

        if not block_id or not title or not start_time or not end_time or not date:
            return jsonify({'message': 'Invalid request data'}), 400


        connection = mysql.connector.connect(
            host="localhost",
            user="root",
            password="root",
            database="focusflowdb"
        )
        cursor = connection.cursor()


        query = """
        UPDATE blocks
        SET Title=%s, Description=%s, StartTime=%s, EndTime=%s, Date=%s
        WHERE block_ID=%s
        """
        cursor.execute(query, (title, description, start_time, end_time, date, block_id))
        connection.commit()

        print(f"Time block with ID {block_id} updated successfully.")

        return jsonify({'message': 'Time block updated successfully'})
    except mysql.connector.Error as err:
        print(f"Database error: {err}")
        return jsonify({'message': f'Database error: {err}'}), 500
    except Exception as e:
        print(f"Error: {e}")
        return jsonify({'message': f'Failed to update time block: {e}'}), 500
    finally:
        if 'connection' in locals() and connection.is_connected():
            cursor.close()
            connection.close()

@app.route('/delete_time_block', methods=['DELETE'])
def delete_time_block():
    try:
        data = request.get_json()
        print(f"Received data for deleting time block: {data}")

        block_id = data.get('id')

        if not block_id:
            return jsonify({'message': 'Invalid request data'}), 400


        connection = mysql.connector.connect(
            host="localhost",
            user="root",
            password="root",
            database="focusflowdb"
        )
        cursor = connection.cursor()

 
        query = "DELETE FROM blocks WHERE block_ID=%s"
        cursor.execute(query, (block_id,))
        connection.commit()

        print(f"Time block with ID {block_id} deleted successfully.")

        return jsonify({'message': 'Time block deleted successfully'})
    except mysql.connector.Error as err:
        print(f"Database error: {err}")
        return jsonify({'message': f'Database error: {err}'}), 500
    except Exception as e:
        print(f"Error: {e}")
        return jsonify({'message': f'Failed to delete time block: {e}'}), 500
    finally:
        if 'connection' in locals() and connection.is_connected():
            cursor.close()
            connection.close()
            
if __name__ == '__main__':
    app.run(debug=True)  
