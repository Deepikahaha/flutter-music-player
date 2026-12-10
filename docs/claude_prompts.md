# Claude Prompts

These are the main prompts I used with Claude while planning, building, and testing the music player.

## 1. Understanding the testing workflow

**Prompt**
> i have decided to make this music player app, i will make it as it is mentioned in this video so thats done, but the next part is the playwright automated testing and using pytest to check if they passed or failed to generate a report and my work is done. ... do i have to use a fastapi for my system as well? to test it using playwright? and do i manually click all the parts of the website when i run playwright ... then i run pytest but i have to create the test cases myself first ... so i plan on testing my system using those too is that a good idea? but first give me a brief architecture description of my system ...

**Claude's answer**
Claude said I do not need FastAPI, because Playwright only needs a web address. I write the test code once and Playwright does the clicking. Pytest runs the tests and pytest-html makes the report. Claude also warned that Flutter web draws on a canvas, so I need semantics labels.

**What I did**
I chose Python with pytest and Playwright, and I served the built Flutter app for the tests.

## 2. Bottom navigation bar instead of the drawer

**Prompt**
> if i dont add the drawer with two pages and settings with animation and instead use a bottom navigation bar does that make it easier to code as well? short answer. i want to keep it as a bottom navigation bar.

**Claude's answer**
Claude said it is easier. I keep one screen with a selected tab index, remove the Navigator push and pop code, and switch to the Now Playing tab when a song is tapped.

**What I did**
I replaced the drawer with a bottom navigation bar with three tabs: Playlist, Now Playing, and Settings.

## 3. Requirements and architecture documents

**Prompt**
> I finished the coding ... so I have uploaded all my code files here so I want you to give me the final requirements and architecture markdown files that captures the entire essence of the project.

**Claude's answer**
Claude wrote `requirements.md` and `architecture.md` from my code files, and listed the limits of the app, like the placeholder icons.

**What I did**
I used them as the base, then updated them to match my final code and tests.

## 4. Test setup and test files

**Prompt**
> I finished the coding, so now I want to add automated tests inside the same Flutter project, using Python with pytest and Playwright. ... I want to write a conftest.py that sets the base URL, allows audio autoplay in Chromium, clicks the hidden accessibility button ... three test files, one for each tab ... so i want you to also give me the new folder layout for after the files for the tests as well and give me the test files for them and other remaining files as well.

**Claude's answer**
Claude gave me `conftest.py`, `helpers.py`, four test files, `pytest.ini`, `requirements.txt`, and a folder layout. It warned me that the tests were not run yet, so the locators might need fixing.

**What I did**
I ran the tests, fixed the problems, and put the tests in my own folder, `tests_pnp`.

## 5. Writing the issues file

**Prompt**
> I hit some problems along the way. My images and songs said "asset not found" even though the files were in the folder ... Playwright could not see my Flutter buttons, and "get_by_label" found nothing. My clicks were also blocked by an empty element that said "intercepts pointer events" ... Can you help me fix these, and now that all 19 tests passed, help me write my issues file?

**Claude's answer**
Claude wrote `issues.md` with the app issues and the test issues, plus the test results and what I would improve. It told me to correct the lines it was unsure about.

**What I did**
I edited it so every issue matches what really happened to me.

## 6. Components diagram

**Prompt**
> give me the code for that draw.io image please for that diagram which i can edit here myself

**Claude's answer**
Claude made a `components.drawio` file that I can open and edit in draw.io. It shows the widgets, the two providers, and the audio and song parts.

**What I did**
I used it as the base for the components diagram in my architecture document.