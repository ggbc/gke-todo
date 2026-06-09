from flask import Flask, jsonify, request
import psycopg2, os


app = Flask(__name__)


def get_db():
    return psycopg2.connect(
        host=os.environ['DB_HOST'],
        database=os.environ['DB_NAME'],
        user=os.environ['DB_USER'],
        password=os.environ['DB_PASSWORD']
    )


@app.route('/api/tasks', methods=['GET'])
def get_tasks():
    conn = get_db()
    cur = conn.cursor()
    cur.execute('SELECT id, title, done FROM tasks')
    rows = cur.fetchall()
    return jsonify([{'id':r[0],'title':r[1],'done':r[2]} for r in rows])


@app.route('/api/tasks', methods=['POST'])
def add_task():
    data = request.json
    conn = get_db()
    cur = conn.cursor()
    cur.execute('INSERT INTO tasks (title) VALUES (%s) RETURNING id', (data['title'],))
    conn.commit()
    return jsonify({'id': cur.fetchone()[0]}), 201


if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)
