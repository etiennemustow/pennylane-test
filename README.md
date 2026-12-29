# Problem statement

### It's dinner time!

Create an application that helps users find relevant recipes they can prepare with ingredients they already have at home.

## User stories

- As a user, I want to enter ingredients I have at home so I can discover recipes without shopping first.
- As a user, I want recipes ranked by ingredient coverage so I can prioritize meals requiring the fewest additional ingredients.
- As a user, I want to see missing ingredients and each recipe's ingredient list so I can decide what to make.

## Solution

What's in the Fridge? is a Ruby on Rails JSON API, React frontend, and PostgreSQL-backed recipe finder. Add ingredients from the pantry or autocomplete suggestions; results are ranked by the percentage of each recipe's ingredients available, then by the number of matched ingredients. Each result shows the missing items, time, rating, and ingredient list.

The recipe dataset contains 10,013 scraped records. Duplicate recipe titles are consolidated during import. Its records include ingredients, prep/cook times, ratings, category, author, and image, but no preparation instructions or source recipe URLs. The detail view preserves original ingredient lines and does not invent cooking steps.

## Run locally

Requirements: Ruby 3.2+, Rails 8.1, PostgreSQL, and Node.js 20.19+.

1. Install backend dependencies with `bundle install`.
2. Create and migrate the database with `bin/rails db:create db:migrate`.
3. Import the included dataset with `bin/rails recipes:import`.
4. Install frontend dependencies with `cd frontend && npm install`.
5. Start Rails with `bin/rails server` in one terminal.
6. Start React with `cd frontend && npm run dev` in another terminal, then open the URL Vite prints (normally `http://localhost:5173`). The Vite development server proxies `/api` requests to Rails on port 3000.

The compressed source dataset is included at `data/recipes-en.json.gz`. The importer can also read uncompressed JSON with `FILE=/path/to/recipes-en.json bin/rails recipes:import` and is safe to rerun.

## API

- `GET /api/v1/ingredients?query=tom` returns ingredient suggestions.
- `POST /api/v1/recipes/match` accepts `{"ingredients":["tomato","rice"]}` and returns ranked matches, coverage percentages, matched ingredients, and missing ingredients.
- `GET /api/v1/recipes` optionally accepts a `query` title search.
- `GET /api/v1/recipes/:id` returns recipe metadata and original ingredient lines.

## Tests

Run the Rails tests with `bin/rails test`. Build the frontend with `cd frontend && npm run build`.

## Assignment notes

The prototype focuses on the ingredient-to-recipe journey and intentionally omits accounts, meal planning, shopping lists, and AI features. The supplied source dataset is available at [recipes-en.json.gz](https://pennylane-interviewing-assets-20220328.s3.eu-west-1.amazonaws.com/recipes-en.json.gz).
