import '../models/skin_question.dart';

const List<SkinQuestion> skinQuestions = [

  // Question 1 - Skin condition after washing
  SkinQuestion(
    question: 'How does your face feel 30 minutes after washing?',
    answers: [
      SkinAnswer(text: 'Tight, dry, or flaky', category: 'Dry', score: 2),
      SkinAnswer(text: 'Shiny and oily all over', category: 'Oily', score: 2),
      SkinAnswer(text: 'Oily around my T-zone only', category: 'Combination', score: 2),
      SkinAnswer(text: 'Comfortable and balanced', category: 'Normal', score: 2),
    ],
  ),

  // Question 2 - Oil production
  SkinQuestion(
    question: 'How does your skin usually look a few hours after washing?',
    answers: [
      SkinAnswer(text: 'Dry or dull', category: 'Dry', score: 2),
      SkinAnswer(text: 'Shiny across most of my face', category: 'Oily', score: 2),
      SkinAnswer(text: 'Shiny only around my T-zone', category: 'Combination', score: 2),
      SkinAnswer(text: 'Neither dry nor oily', category: 'Normal', score: 2),
    ],
  ),

  // Question 3 - Pore visibility
  SkinQuestion(
    question: 'Where are your pores most noticeable?',
    answers: [
      SkinAnswer(text: 'Hardly visible anywhere', category: 'Dry', score: 1),
      SkinAnswer(text: 'Visible across most of my face', category: 'Oily', score: 1),
      SkinAnswer(text: 'Mostly around my nose and forehead', category: 'Combination', score: 1),
      SkinAnswer(text: 'Slightly visible but not prominent', category: 'Normal', score: 1),
    ],
  ),

  // Question 4 - Skin dryness
  SkinQuestion(
    question: 'How often does your skin feel dry or flaky?',
    answers: [
      SkinAnswer(text: 'Almost every day', category: 'Dry', score: 2),
      SkinAnswer(text: 'Sometimes, mainly on my cheeks', category: 'Combination', score: 2),
      SkinAnswer(text: 'Rarely, my skin feels balanced', category: 'Normal', score: 2),
      SkinAnswer(text: 'Rarely, my skin is usually oily', category: 'Oily', score: 2),
    ],
  ),

  // Question 5 - Acne frequency
  SkinQuestion(
    question: 'How often do you experience acne breakouts?',
    answers: [
      SkinAnswer(text: 'Very often', category: 'Acne', score: 3),
      SkinAnswer(text: 'A few times each month', category: 'Acne', score: 2),
      SkinAnswer(text: 'Occasionally', category: 'Acne', score: 1),
      SkinAnswer(text: 'Rarely or never', category: 'Acne', score: 0),
    ],
  ),

  // Question 6 - Product sensitivity
  SkinQuestion(
    question: 'How does your skin react when trying a new skincare product?',
    answers: [
      SkinAnswer(text: 'Often becomes red, itchy, or irritated', category: 'Sensitive', score: 3),
      SkinAnswer(text: 'Sometimes feels mild stinging or redness', category: 'Sensitive', score: 2),
      SkinAnswer(text: 'Usually no reaction', category: 'Sensitive', score: 0),
      SkinAnswer(text: 'I am not sure', category: 'Unknown', score: 0),
    ],
  ),

  // Question 7 - Redness and irritation
  SkinQuestion(
    question: 'How often does your face become red or irritated?',
    answers: [
      SkinAnswer(text: 'Very often', category: 'Sensitive', score: 3),
      SkinAnswer(text: 'Sometimes', category: 'Sensitive', score: 2),
      SkinAnswer(text: 'Rarely', category: 'Sensitive', score: 1),
      SkinAnswer(text: 'Never', category: 'Sensitive', score: 0),
    ],
  ),

  // Question 8 - Oil distribution
  SkinQuestion(
    question: 'How does your skin usually feel throughout the day?',
    answers: [
      SkinAnswer(text: 'Dry across most of my face', category: 'Dry', score: 2),
      SkinAnswer(text: 'Oily across most of my face', category: 'Oily', score: 2),
      SkinAnswer(text: 'Oily T-zone with normal or dry cheeks', category: 'Combination', score: 2),
      SkinAnswer(text: 'Comfortable and balanced', category: 'Normal', score: 2),
    ],
  ),

  // Question 9 - Overall skin condition
  SkinQuestion(
    question: 'Which description best matches your skin most days?',
    answers: [
      SkinAnswer(text: 'Dry and rough', category: 'Dry', score: 2),
      SkinAnswer(text: 'Oily and shiny', category: 'Oily', score: 2),
      SkinAnswer(text: 'Oily T-zone with drier cheeks', category: 'Combination', score: 2),
      SkinAnswer(text: 'Smooth and balanced', category: 'Normal', score: 2),
    ],
  ),

  // Question 10 - Main skin concern
  SkinQuestion(
    question: 'What is your main skin concern right now?',
    answers: [
      SkinAnswer(text: 'Dryness and dehydration', category: 'Concern', score: 0),
      SkinAnswer(text: 'Excess oil and shine', category: 'Concern', score: 0),
      SkinAnswer(text: 'Acne and clogged pores', category: 'Concern', score: 0),
      SkinAnswer(text: 'Redness and irritation', category: 'Concern', score: 0),
    ],
  ),
];
