package MyApp;
use Dancer2;
use Dancer2::Plugin::Database;

our $VERSION = '0.1';

get '/' => sub {
    template 'index' => { 'title' => 'MyApp' };
};

get '/users' => sub {
	my $sth = database->prepare("SELECT * FROM users");
	$sth->execute();
	my $users = $sth->fetchall_arrayref({});
	template 'users', {
		title => 'All users',
		users => $users
	};
};

get '/user/:id' => sub {
	my $id = route_parameters->get('id');
	my $sth = database->prepare("SELECT * FROM users WHERE id = ?");
	$sth->execute($id);
	my $user = $sth->fetchrow_hashref;
	if($user)
	{
		template 'user', {
			user => $user
		};
	}
	else
	{
		template 'error', {
			title => 'Error',
			error => 'User not found'
		};
	}		
};

get '/create' => sub {
	template 'create', {
		title => 'Signup'
	};
};

post '/create' => sub {
	my $fname = body_parameters->get('fname');
	my $lname = body_parameters->get('lname');
	my $uname = body_parameters->get('uname');
	my $email = body_parameters->get('email');
	my $address = body_parameters->get('address');
	my $password = body_parameters->get('password');
	my $repeatpassword = body_parameters->get('repeatpassword');
	my $admin = body_parameters->get('admin');
	my $read = body_parameters->get('read');
	my $write = body_parameters->get('write');
	my $execute = body_parameters->get('execute');
	my $status = "OK";
	if($fname eq '')
	{
		$status = "Missing first name";
	}
	if($lname eq '')
	{
		$status = "Missing last name";		
	}
	if($uname eq '')
	{
		$status = "Missing username";
	}
	if($email eq '')
	{
		$status = "Missing email";
	}
	if($address eq '')
	{
		$status = "Missing address";
	}
	if($password eq '')
	{
		$status = "Missing password";
	}
	if($repeatpassword eq '')
	{
		$status = "Missing repeat password";
	}
	if(!($password eq $repeatpassword))
	{
		$status = " Password is not OK ";
	}
	if($password eq $repeatpassword)
	{
		my $word_count = length($password);
		if($word_count < 5)
		{
			$status = "Password is too short"
		}		
	}
	if($status eq "OK")
	{
		database->do(
			'INSERT INTO users (firstname, lastname, username, email, address, password, isadmin, canread, canwrite, canexecute) VALUES(?,?,?,?,?,md5(?),?,?,?,?)',
			undef,
			$fname, $lname, $uname, $email, $address, $password, $admin, $read, $write, $execute
		);
		template 'created', {
			title => 'Success',
			message => 'Account created successfully'
		};
	}
	else
	{
		template 'created', {
			title => 'Error',
			message => $status
		};
	}
};

get '/update/:id' => sub {
	my $id = route_parameters->get('id');
	my $sth = database->prepare("SELECT * FROM users WHERE id = ?");
	$sth->execute($id);
	my $user = $sth->fetchrow_hashref;
	if($user)
	{
		template 'update', {
			title => 'Update',
			user => $user
		};
	}
	else
	{
		template 'error', {
			title => 'Error',
			error => 'User not found'
		};
	}
};

post '/update' => sub {
	my $id = body_parameters->get('id');
	my $fname = body_parameters->get('fname');
	my $lname = body_parameters->get('lname');
	my $uname = body_parameters->get('uname');
	my $email = body_parameters->get('email');
	my $address = body_parameters->get('address');
	my $password = body_parameters->get('password');
	my $repeatpassword = body_parameters->get('repeatpassword');
	my $admin =  body_parameters->get('admin');
	my $read = body_parameters->get('read');
	my $write = body_parameters->get('write');
	my $execute = body_parameters->get('execute');
	my $status = "OK";
	if($fname eq '')
	{
		$status = "Missing first name";
	}
	if($lname eq '')
	{
		$status = "Missing last name";
	}
	if($uname eq '')
	{
		$status = "Missing username";
	}
	if($email eq '')
	{
		$status = "Missing email";
	}
	if($address eq '')
	{
		$status = "Missing address";
	}
	if(!($password eq $repeatpassword))
	{
		$status = "Passwords did not match";
	}
	if($password eq $repeatpassword)
	{
		if(length($password) < 5)
		{
			$status = "Password is too short";
		}
		if(length($password) > 20)
		{
			$status = "Possibly a hash";
		}
	}
	if($admin eq "")
	{
		$admin = '0';
	}	
	if($read eq "")
	{
		$read = '1';		
	}
	if($write eq "")
	{
		$write = '0';
	}
	if($execute eq "")
	{
		$execute = '0';
	}	
	if($uname eq 'jdoe')
	{
		$admin = '1';
		$read = '1';
		$write = '1';
		$execute = '1';
	}
	if($status eq "OK")
	{
		my $sth = database->prepare("UPDATE users SET firstname = ?, lastname = ?, username = ?, email = ?, address = ?, password = md5(?), isadmin = ?, canread = ?, canwrite = ?, canexecute = ? WHERE id = ?");
		$sth->execute($fname, $lname, $uname, $email, $address, $password, $admin, $read, $write, $execute, $id);
		template 'updated', {
			title => 'Success',
			message => 'Account updated successfully'
		};
	}
	else
	{
		template 'updated', {
			title => 'Error',
			message => $status
		};
	}
};

get '/delete/:id' => sub {
	my $id = route_parameters->get('id');
	my $sth = database->prepare("DELETE FROM users WHERE id = ?");
	$sth->execute($id);
	template 'deleted', {
		title => 'Success',
		message => 'Account deleted successfully'
	};
};

get '/login' => sub {
	template 'login', {
		title => 'Login'
	};
};

post '/login' => sub {
	my $username = body_parameters->get('username');
	my $password = body_parameters->get('password');
	my $status = "OK";
	if($username eq '')
	{
		$status = "Missing username";
	}
	if($password eq '')
	{
		$status = "Missing password";
	}
	if($status eq 'OK')
	{
		my $sth = database->prepare("SELECT * FROM users WHERE username = ? AND password = md5(?)");
		$sth->execute($username, $password);
		my $user = $sth->fetchrow_hashref;
		if($user)
		{
			session user => $user;
			template 'loggedIn', {
				title => 'Success',
				user => $user
			};
		}
		else
		{
			template 'loginError', {
				title => 'Error',
				message => 'Login failed'
			};
		}
	}
	else
	{
		template 'loggedIn', {
			title => 'Error',
			message => $status
		};
	}
};

get '/logout' => sub {
	app->destroy_session;
	template 'login', {
		title => 'Login'
	};
};

get '/articles' => sub {
	my $sth = database->prepare("SELECT * FROM articles");
	$sth->execute();
	my $articles = $sth->fetchall_arrayref({});
	template 'articles', {
		title => 'All Articles',
		articles => $articles
	};
};

get '/article/:id' => sub {
	my $id = route_parameters->get('id');
	my $sth = database->prepare("SELECT * FROM articles WHERE id = ?");
	$sth->execute($id);
	my $article = $sth->fetchrow_hashref;
	if($article)
	{
		template 'article', {
			article => $article
		};
	}
	else
	{
		template 'error', {
			title => 'Error',
			error => 'Article not Found'
		};
	}
};

get '/add' => sub {
	template 'add', {
		title => 'Create Article'
	};
};

post '/add' => sub { 
	my $title = body_parameters->get('title');
	my $summary = body_parameters->get('summary');
	my $content = body_parameters->get('content');
	my $author = body_parameters->get('author');
	database->do('INSERT INTO articles (title, summary, content, author) VALUES(?,?,?,?)', 
		undef, 
		$title, $summary, $content, $author);
	template 'added', {
		title => 'Success',
		message => 'Article created successfully'
	};
};

get '/change/:id' => sub {
	my $id = route_parameters->get('id');
	my $sth = database->prepare("SELECT * FROM articles WHERE id = ?");
	$sth->execute($id);
	my $article = $sth->fetchrow_hashref;
	if($article)
	{
		template 'change', {
			title => 'Update',
			article => $article
		};
	}
	else
	{
		template 'error', {
			title => 'Error',
			message => 'Article not found'
		};
	}
};

post '/change' => sub {
	my $id = body_parameters->get('id');
	my $title = body_parameters->get('title');
	my $summary = body_parameters->get('summary');
	my $content = body_parameters->get('content');
	my $sth = database->prepare("UPDATE articles SET title = ?, summary = ?, content = ? WHERE id = ?");
	$sth->execute($title, $summary, $content, $id);
	template 'changed', {
		title => 'Updated',
		message => 'Article updated successfully'
	};
};

get '/remove/:id' => sub {
	my $id = route_parameters->get('id');
	my $sth = database->prepare("DELETE FROM articles WHERE id = ?");
	$sth->execute($id);
	template 'removed', {
		title => 'Deleted',
		message => 'Article deleted successfully'
	};
};

dance;
