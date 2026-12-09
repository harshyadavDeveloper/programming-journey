/*
========================================================
   FLUTTER BLOC — DAY 12: BlocConsumer + MultiBlocListener
========================================================

Lesson: BlocConsumer, MultiBlocListener, login button

Topics:
- BlocConsumer = BlocListener + BlocBuilder
- Independent listenWhen and buildWhen
- Choosing the right widget
- MultiBlocListener

IMPORTANT:
- Everything in this file is predict-and-explain. Write
  code answers inside the answer comments.
- Assume the login state from Day 08:
  LoginBlocState has email, password, message and
  loginStatus, where LoginState is
  { initial, loading, success, error }.
*/

/*
========================================================
Q1. UMBRELLA THEORY — BlocConsumer
========================================================

Explain this as if answering an interview question:
"What is BlocConsumer and when would you use it?"

Cover these points:
- What two widgets does it combine, and what does each
  callback return?
- What happens if you leave out buildWhen? What happens if
  you leave out listenWhen?
- Does it improve performance compared with a BlocListener
  wrapping a BlocBuilder?
- When should you NOT use it? Give two cases.
- What is MultiBlocListener, and does it change behaviour?

Your answer:
- BlocConsumer is a widget from the Flutter Bloc package that combines BlocBuilder and BlocListener. BlocBuilder is responsible for rebuilding the UI based on state 
changes, whereas BlocListener handles one-time side effects such as navigation, showing snackbars or displaying dialogs. BlocConsumer provides two callbacks: builder, 
which returns a Widget, and listener, which is a void callback. It also provides optional buildWhen and listenWhen conditions to control when the builder and listener 
should execute.

- If we don't provide buildWhen, the builder is eligible to execute on every state change. Similarly, without listenWhen, the listener executes for every state change.

- BlocConsumer doesn't provide an inherent performance improvement over nesting BlocListener and BlocBuilder. Its main advantage is reducing boilerplate and improving 
readability.

- I wouldn't use BlocConsumer when I only need UI rebuilding or when I only need side effects. In those cases, BlocBuilder or BlocListener respectively is sufficient.
for displaying a list fetched from the api or a textfield that displays value from the state i would use bloc builder only. to display a snack bar after a successfull
operation without rebuilding any UI i would use listner.

- We also have MultiBlocListener, which allows us to register multiple listeners in a list instead of nesting them. It doesn't change their behaviour; it simply 
improves code readability.


*/

/*
========================================================
Q2. WRITE THE LOGIN BUTTON
========================================================

Write (as code, in the answer comment) a BlocConsumer for
the Login button with these requirements:
- While loginStatus is loading, the button area shows a
  CircularProgressIndicator.
- Otherwise it shows an ElevatedButton that adds
  SubmitForm. While loading, that button must not be
  tappable.
- A snackbar appears for error (showing state.message) and
  for success. No snackbar for loading.
- The builder must rebuild only when loginStatus changes.
  The listener must run only when loginStatus changes.
*/
/*
Questions:
- Write the BlocConsumer.
- Scenario: the screen opens, the user types three
  characters in the email field, taps Login, and the server
  rejects it. How many times does your builder run in
  total, and how many times is your listener invoked?
- Why does the old version (buildWhen: false) need no
  builder rebuilds at all, and why is that not a good use
  of BlocConsumer?

Your answer:


BlocConsumer<LoginBloc, LoginBlocState>(
  buildWhen: (previous, current) =>
      previous.loginStatus != current.loginStatus,

  listenWhen: (previous, current) =>
      previous.loginStatus != current.loginStatus,

  listener: (context, state) {
    if (state.loginStatus == LoginState.error) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(state.message)),
        );
    }

    if (state.loginStatus == LoginState.success) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Login successful')),
        );
    }
  },

  builder: (context, state) {
    if (state.loginStatus == LoginState.loading) {
      return const CircularProgressIndicator();
    }

    return ElevatedButton(
      onPressed: () {
        context.read<LoginBloc>().add(SubmitForm());
      },
      child: const Text('Login'),
    );
  },
);

- builder builds 3 times one is the intital build 2nd is for loading state and third is for error state. listner gets invoked 2 times one is for loading state and second
is for error state. 

- The builder still executes once when the widget is initially created. But after that, it will not rebuild in response to any state emission.
If we only need side effects and don't need to rebuild UI, use BlocListener instead of BlocConsumer.


*/

/*
========================================================
Q3. CHOOSE THE RIGHT WIDGET
========================================================

For each case, choose BlocBuilder, BlocListener,
BlocConsumer or MultiBlocListener, and justify it in one
sentence:

  (a) Show a snackbar when an API call fails. Nothing on
      the screen changes.
  (b) Show a list of posts from state. No side effect.
  (c) A submit button that shows a spinner while loading
      AND a snackbar when the request fails.
  (d) The screen must navigate to Home when login
      succeeds, and a separate widget far away in the
      tree shows the current login status text.
  (e) A screen must react to LoginBloc success by
      navigating, and also to a SettingsCubit change by
      showing a snackbar. Neither affects the UI.

Your answer:

(a) BlocListener. The API failure is a one-off side effect (a snackbar) that doesn't change the widget tree, so there's no need to rebuild anything.

(b) BlocBuilder. The list is pure UI derived from state with no side effect, so BlocBuilder rebuilds the widget whenever the state changes.

(c) BlocConsumer. The same state drives both the spinner (build) and the failure snackbar (side effect), so BlocConsumer combines the two in one widget. buildWhen 
and listenWhen can filter each independently.

(d) BlocListener + BlocBuilder. Use a BlocListener on the screen to navigate to Home on success, and a separate BlocBuilder in the far-away widget to render the 
login status text. They live in different parts of the tree, so one BlocConsumer can't cover both.

(e) MultiBlocListener. Both reactions are side effects (navigation and a snackbar) from two different sources (LoginBloc and SettingsCubit), so MultiBlocListener 
groups them in one widget without nesting multiple BlocListeners.

*/

/*
========================================================
Q4. MultiBlocListener
========================================================

Write (as code, in the answer comment) a MultiBlocListener
that listens to:
  - LoginBloc: when loginStatus becomes success, navigate
    (write a comment where the navigation call goes)
  - SettingsCubit: when a message is not empty, show a
    snackbar

Questions:
- Write it.
- Does it behave differently from two nested
  BlocListeners? Why or why not?
- Where must the BlocProviders for LoginBloc and
  SettingsCubit sit relative to this widget, and what
  happens if they sit below it? (Day 08 Q4)

Your answer:

MultiBlocListener(
  listeners: [
    BlocListener<LoginBloc, LoginBlocState>(
      listenWhen: (previous, current) =>
          previous.loginStatus != current.loginStatus,
      listener: (context, state) {
        if (state.loginStatus == LoginStatus.success) {
          // Navigate to the HomePage here.
          // Navigator.pushReplacement(...);
        }
      },
    ),

    BlocListener<SettingsCubit, SettingsState>(
      listener: (context, state) {
        if (state.message.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
            ),
          );
        }
      },
    ),
  ],
  child: const HomePage(),
)

- no it does not behave differently. because internally it is simple convinient way to organise multiple bloc listners widget. both listen independently to their 
respective bloc/cubit changes.

- Both LoginBloc and SettingsCubit must be provided above the MultiBlocListener in the widget tree. The listeners will not be able to find their respective providers 
because BlocListener looks up the nearest matching provider using the BuildContext available to it. You will get a ProviderNotFoundException (or a corresponding 
provider lookup error).
Note: BlocProvider must be an ancestor of the BlocListener that needs to access it.

*/

void main() {}

/*
========================================================
                  END OF DAY 12
========================================================
*/
