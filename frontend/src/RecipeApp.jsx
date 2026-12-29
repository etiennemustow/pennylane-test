import { useEffect, useState } from 'react'
import { ArrowUpRight, Check, ChefHat, Clock3, LoaderCircle, Plus, Search, Star, X } from 'lucide-react'
import './RecipeApp.css'

const quickAdds = ['chicken', 'eggs', 'rice', 'tomato', 'onion']

function formatTime(prep, cook) {
  const total = (prep || 0) + (cook || 0)
  return total ? `${total} min` : 'Time not listed'
}

function App() {
  const [ingredients, setIngredients] = useState([])
  const [input, setInput] = useState('')
  const [suggestions, setSuggestions] = useState([])
  const [recipes, setRecipes] = useState(null)
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState('')
  const [activeRecipe, setActiveRecipe] = useState(null)
  const [detailLoading, setDetailLoading] = useState(false)

  useEffect(() => {
    const query = input.trim()
    if (query.length < 2) {
      setSuggestions([])
      return undefined
    }

    const controller = new AbortController()
    const timer = window.setTimeout(async () => {
      try {
        const response = await fetch(`/api/v1/ingredients?query=${encodeURIComponent(query)}`, { signal: controller.signal })
        if (!response.ok) return
        const data = await response.json()
        setSuggestions(data.ingredients || [])
      } catch (requestError) {
        if (requestError.name !== 'AbortError') setSuggestions([])
      }
    }, 140)

    return () => {
      window.clearTimeout(timer)
      controller.abort()
    }
  }, [input])

  function addIngredient(value) {
    const name = value.trim().replace(/,$/, '')
    if (!name || ingredients.some((item) => item.toLowerCase() === name.toLowerCase())) {
      setInput('')
      setSuggestions([])
      return
    }
    setIngredients((current) => [...current, name])
    setInput('')
    setSuggestions([])
  }

  function removeIngredient(name) {
    setIngredients((current) => current.filter((item) => item !== name))
  }

  async function findRecipes(event) {
    event?.preventDefault()
    if (!ingredients.length) return

    setLoading(true)
    setError('')
    setActiveRecipe(null)
    try {
      const response = await fetch('/api/v1/recipes/match', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ ingredients }),
      })
      const data = await response.json()
      if (!response.ok) throw new Error(data.error || 'Recipes could not be loaded.')
      setRecipes(data.recipes)
    } catch (requestError) {
      setError('Could not reach the recipe pantry. Check that the Rails API is running, then try again.')
    } finally {
      setLoading(false)
    }
  }

  async function showDetails(recipe) {
    setActiveRecipe(recipe)
    setDetailLoading(true)
    try {
      const response = await fetch(`/api/v1/recipes/${recipe.id}`)
      if (!response.ok) throw new Error('Recipe details unavailable')
      const data = await response.json()
      setActiveRecipe(data.recipe)
    } catch {
      setActiveRecipe(recipe)
    } finally {
      setDetailLoading(false)
    }
  }

  return (
    <div className="app-shell">
      <header className="topbar">
        <a className="wordmark" href="/" aria-label="What's in the Fridge home">
          <span className="wordmark-mark"><ChefHat size={17} strokeWidth={2.2} /></span>
          <span>what's in the <b>fridge?</b></span>
        </a>
        <span className="topbar-note">A little help with dinner</span>
      </header>

      <main>
        <section className="intro">
          <p className="eyebrow"><span /> THE EVERYDAY RECIPE FINDER</p>
          <h1>Dinner starts with<br /><em>what you have.</em></h1>
          <p className="intro-copy">Tell us what’s in your kitchen. We’ll find the recipes that make the most of it.</p>
        </section>

        <section className="workbench" aria-label="Recipe finder">
          <aside className="pantry-panel">
            <div className="section-heading">
              <div>
                <span className="step-label">01 / YOUR PANTRY</span>
                <h2>What have you got?</h2>
              </div>
              <span className="ingredient-count">{ingredients.length.toString().padStart(2, '0')}</span>
            </div>
            <p className="panel-hint">Add the ingredients you’d like to use.</p>

            <div className="ingredient-well">
              {ingredients.length === 0 && <span className="well-placeholder">Your ingredients will show up here</span>}
              {ingredients.map((name) => (
                <span className="ingredient-chip" key={name}>
                  {name}
                  <button type="button" aria-label={`Remove ${name}`} onClick={() => removeIngredient(name)}><X size={13} /></button>
                </span>
              ))}
              <form className="ingredient-form" onSubmit={(event) => { event.preventDefault(); addIngredient(input) }}>
                <input
                  aria-label="Add an ingredient"
                  autoComplete="off"
                  value={input}
                  onChange={(event) => setInput(event.target.value)}
                  onKeyDown={(event) => {
                    if (event.key === ',' || event.key === 'Enter') {
                      event.preventDefault()
                      addIngredient(input)
                    }
                  }}
                  placeholder={ingredients.length ? 'Add one more…' : 'Add an ingredient…'}
                />
                <button className="icon-button add-button" type="submit" aria-label="Add ingredient"><Plus size={17} /></button>
                {suggestions.length > 0 && (
                  <ul className="suggestions" role="listbox" aria-label="Ingredient suggestions">
                    {suggestions.map((item) => (
                      <li key={item.name}>
                        <button type="button" role="option" onClick={() => addIngredient(item.name)}>{item.name}<Plus size={14} /></button>
                      </li>
                    ))}
                  </ul>
                )}
              </form>
            </div>

            <div className="quick-adds">
              <span>QUICK ADD</span>
              {quickAdds.map((name) => (
                <button key={name} type="button" onClick={() => addIngredient(name)} disabled={ingredients.some((item) => item.toLowerCase() === name)}>{name}</button>
              ))}
            </div>

            <button className="find-button" type="button" onClick={findRecipes} disabled={!ingredients.length || loading}>
              {loading ? <LoaderCircle size={17} className="spin" /> : <Search size={17} />}
              {loading ? 'Finding your recipes…' : 'Find recipes'}
              {!loading && <ArrowUpRight size={17} />}
            </button>
            {error && <p className="error-message" role="alert">{error}</p>}
          </aside>

          <section className="results-panel" aria-live="polite">
            <div className="results-heading">
              <div>
                <span className="step-label">02 / THE SHORTLIST</span>
                <h2>{recipes ? `${recipes.length} recipes to try` : 'Your next good meal'}</h2>
              </div>
              {recipes && <span className="sort-note">FEWEST MISSING FIRST <span>↘</span></span>}
            </div>

            {recipes === null ? (
              <div className="empty-state">
                <div className="empty-doodle"><Search size={21} strokeWidth={1.6} /></div>
                <p className="empty-title">A good dinner is already in there.</p>
                <p>Add a few ingredients and we’ll see what fits.</p>
              </div>
            ) : recipes.length === 0 ? (
              <div className="empty-state no-results">
                <div className="empty-doodle"><ChefHat size={22} strokeWidth={1.6} /></div>
                <p className="empty-title">Nothing quite matched this time.</p>
                <p>Try adding another ingredient or removing a specific one.</p>
              </div>
            ) : (
              <div className="recipe-list">
                {recipes.map((recipe, index) => (
                  <button className="recipe-row" key={recipe.id} type="button" onClick={() => showDetails(recipe)}>
                    <span className="recipe-index">{String(index + 1).padStart(2, '0')}</span>
                    <span className="recipe-thumb">
                      <ChefHat className="recipe-fallback" size={21} />
                      {recipe.image_url && <img src={recipe.image_url} alt="" loading="lazy" onError={(event) => event.currentTarget.remove()} />}
                    </span>
                    <span className="recipe-info">
                      <span className="recipe-title">{recipe.title}</span>
                      <span className="recipe-meta"><Clock3 size={13} /> {formatTime(recipe.prep_time, recipe.cook_time)} <span className="meta-divider">·</span> {recipe.total_ingredients} ingredients</span>
                      <span className="recipe-missing">{recipe.missing_ingredients.length ? `Missing: ${recipe.missing_ingredients.join(', ')}` : 'You have everything'}</span>
                    </span>
                    <span className={`match-score ${recipe.match_percentage === 100 ? 'perfect' : ''}`}>
                      <b>{recipe.match_percentage}%</b><small>MATCH</small>
                    </span>
                    <ArrowUpRight className="recipe-arrow" size={17} />
                  </button>
                ))}
              </div>
            )}
            {recipes?.length > 0 && <p className="results-footnote">Showing up to 60 recipes, ranked by ingredient coverage.</p>}
          </section>
        </section>
      </main>

      <footer className="footer"><span>GOOD FOOD, LESS WASTE.</span><span>Made for whatever’s in the fridge.</span></footer>

      {activeRecipe && (
        <div className="modal-backdrop" role="presentation" onMouseDown={(event) => { if (event.target === event.currentTarget) setActiveRecipe(null) }}>
          <section className="recipe-dialog" role="dialog" aria-modal="true" aria-labelledby="dialog-title">
            <button className="icon-button close-button" type="button" onClick={() => setActiveRecipe(null)} aria-label="Close recipe details"><X size={19} /></button>
            {activeRecipe.image_url && <img className="dialog-image" src={activeRecipe.image_url} alt="" onError={(event) => { event.currentTarget.hidden = true }} />}
            <div className="dialog-content">
              <span className="step-label">RECIPE DETAILS</span>
              <h2 id="dialog-title">{activeRecipe.title}</h2>
              <div className="dialog-meta">
                <span><Clock3 size={15} /> {formatTime(activeRecipe.prep_time, activeRecipe.cook_time)}</span>
                {activeRecipe.rating && <span><Star size={15} /> {activeRecipe.rating.toFixed(1)}</span>}
                {activeRecipe.category && <span>{activeRecipe.category}</span>}
              </div>
              {detailLoading ? <p className="detail-loading"><LoaderCircle size={16} className="spin" /> Loading ingredients…</p> : (
                <>
                  <h3>Ingredients</h3>
                  <ul className="detail-ingredients">
                    {(activeRecipe.ingredients || []).map((item) => <li key={item.original_text || item.name}><Check size={15} /> {item.original_text || item.name}</li>)}
                  </ul>
                  <p className="source-note">Preparation steps weren’t included in the recipe dataset.</p>
                </>
              )}
            </div>
          </section>
        </div>
      )}
    </div>
  )
}

export default App