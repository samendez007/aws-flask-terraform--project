from flask import Flask, session, render_template

app = Flask(__name__)
app.secret_key = 'your_secret_key'

@app.route('/')
def index():
    if 'visit_id' not in session:
        session['visit_id'] = hex(id(session))[2:]
    total_visits = get_total_visits()
    return render_template('index.html', visit_id=session['visit_id'], total_visits=total_visits)

def get_total_visits():
    return 1000

if __name__ == '__main__':
    app.run()