clc;
clear;

% Game setup
sSize = 16;
zFactor = 5;
BGC = [167 177 183]; % Background color
wordle_scene = simpleGameEngine("wordle_sprites.png", sSize, sSize, zFactor, BGC);

% Load the word list
wordsTable = readtable("Wordle 5 Letter Words.xlsx", 'ReadVariableNames', false);
words = wordsTable{:, 1}; % Extract first column

% Main game
while true
    % picks random word
    targetWord = upper(words{randi(length(words))});
    disp(['Target word (for testing): ', targetWord]); % uncomment later

    % sets the scene
    backgroundColors = ones(6, 5) * 30; % Black for unused sections
    letters = ones(6, 5) * 31;
    drawScene(wordle_scene, backgroundColors, letters);

    % game rounds
    won = false;
    for round = 1:6
        playerGuess = ''; %resets the guess
        letterIndex = 1;  %The position of the letter
        
        % player input
        while true
            key = getKeyboardInput(wordle_scene);
            
            if isscalar(key) && isletter(key) && letterIndex <= 5
                % adds a letter to your guess
                playerGuess = strcat(playerGuess, upper(key));
                letters(round, letterIndex) = double(upper(key)) - 64; % updates letter
                letterIndex = letterIndex + 1;
            elseif strcmp(key, 'backspace') && letterIndex > 1
                % removes last letter
                letterIndex = letterIndex - 1;
                playerGuess = extractBefore(playerGuess, strlength(playerGuess)); % Remove last char
                letters(round, letterIndex) = 31; % Clear sprite
            elseif strcmp(key, 'return') && strlength(playerGuess) == 5
                % submits when "Enter" is pressed
                break;
            end
            
            % Update the scene with the current guess
            drawScene(wordle_scene, backgroundColors, letters);
        end
        
        % provides feedback for the guess
        feedbackColors = ones(1, 5) * 30; % defaults grey
        for i = 1:5
            if playerGuess(i) == targetWord(i)
                feedbackColors(i) = 28; % Green
            elseif contains(targetWord, playerGuess(i))
                feedbackColors(i) = 29; % Yellow
            end
        end
        
        % Update the scene with feedback
        backgroundColors(round, :) = feedbackColors;
        drawScene(wordle_scene, backgroundColors, letters);
        
        % Check for win condition
        if strcmp(playerGuess, targetWord)
            won = true;
            break;
        end
    end
    
    % Display end game scene
    playAgain = endGameScene(wordle_scene, won, targetWord);
    
    % Check if player wants to replay by calling function made below
    if ~playAgain
        break; % Exit the game loop
    end
end

% Function to display end game scene
function playAgain = endGameScene(engine, won, targetWord)
    % Create the end game scene
    endScene = ones(5, 5) * 30; % Black background
    message = ones(5, 5) * 31; % Empty tiles for the message

    % Set message
    if won
        % Display "You Won!" (green background)
        endScene(:, :) = 28; % Green background
        message(2, 2:4) = [25, 15, 21]; % "YOU"
        message(3, 2:4) = [23, 15, 14]; % "WON"
    else
        % Display "You Lost" (yellow background)
        endScene(:, :) = 29; % Yellow background
        message(2, 2:4) = [25, 15, 21]; % "YOU"
        message(3, 2:5) = [12, 15, 19, 20]; % "LOST"
        % shows the correct word
        targetWordChars = double(targetWord) - 64;
        message(4, 1:length(targetWordChars)) = targetWordChars;
    end

    % Add options for replay
    endScene(5, 1) = 28; % Green for "Replay"
    endScene(5, 5) = 29; % Yellow for "Quit"
    message(5, 1) = 18; % "R"
    message(5, 5) = 17; % "Q"
    
    drawScene(engine, endScene, message);

    % Wait for player input
    while true
        key = getKeyboardInput(engine);
        if strcmp(key, 'r')
            playAgain = true;
            break;
        elseif strcmp(key, 'q')
            playAgain = false;
            break;
        end
    end
end