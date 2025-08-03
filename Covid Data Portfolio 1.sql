SELECT * 
FROM PortfolioProject..CovidDeaths
WHERE continent IS NOT NULL
ORDER BY 3,4;

SELECT * 
FROM PortfolioProject..CovidVaccinations
ORDER BY 3,4;

--- Select Data that we are going to be using

SELECT location, date, total_cases, new_cases, total_deaths, population 
FROM PortfolioProject..CovidDeaths
ORDER BY 1,2;

---Total deaths started about a month after the covid started
--- Looking at total cases (how many cases there are in a country) vs total deaths (how many deaths for the entire cases)
--- Shows likelihood of dying if you contract covid in your country
SELECT location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 AS DeathPercentage
FROM PortfolioProject..CovidDeaths
ORDER BY 1,2;

SELECT 
  location, 
  date, 
  total_cases, 
  total_deaths, 
  (CAST(total_deaths AS FLOAT) / total_cases) * 100 AS DeathPercentage
FROM PortfolioProject..CovidDeaths
WHERE location = 'Germany'
ORDER BY 1, 2;


--- Looking at total cases vs population
--- Shows what percentage of population got Covid
SELECT 
  location, 
  date, 
  total_cases, 
  population, 
  (CAST(total_cases AS FLOAT) / population) * 100 AS DeathPercentage
FROM PortfolioProject..CovidDeaths
WHERE location = 'Germany'
ORDER BY 1, 2;

SELECT 
  location, 
  date, 
  population, 
  total_cases, 
  (CAST(total_cases AS FLOAT) / population) * 100 AS PercentPopulationInfected
FROM PortfolioProject..CovidDeaths
---WHERE location LIKE '%states%'
ORDER BY 1, 2;

--- Looking at country with the highest infection rate compared to population
SELECT 
  location,  
  population, 
  MAX(total_cases) AS HighestInfectionCount, 
  (MAX(total_cases) / population) * 100 AS PercentPopulationInfected
FROM PortfolioProject..CovidDeaths
---WHERE location LIKE '%states%'
GROUP BY location, population
ORDER BY PercentPopulationInfected desc;


--- Showing countries with highest death count per population
SELECT 
  location,  
  MAX(CAST(total_deaths AS int)) AS TotalDeathCount
FROM PortfolioProject..CovidDeaths
---WHERE location LIKE '%states%'
WHERE continent IS NOT NULL
GROUP BY location
ORDER BY TotalDeathCount desc;

--- LET'S BREAK THINGS DOWN BY CONTINENT

SELECT 
  continent,  
  MAX(CAST(total_deaths AS int)) AS TotalDeathCount
FROM PortfolioProject..CovidDeaths
---WHERE location LIKE '%states%'
WHERE continent IS NOT NULL
GROUP BY continent
ORDER BY TotalDeathCount desc;

--- Showing continents with the highest death count per population
SELECT 
  continent,  
  MAX(CAST(total_deaths AS int)) AS TotalDeathCount
FROM PortfolioProject..CovidDeaths
---WHERE location LIKE '%states%'
WHERE continent IS NOT NULL
GROUP BY continent
ORDER BY TotalDeathCount desc;

--- Global numbers
SELECT   
  SUM(CAST(new_cases AS float)) AS total_cases,
  SUM (CAST(new_deaths AS float)) AS total_deaths, 
  SUM(CAST(new_deaths AS float))/ SUM(CAST(new_cases AS float))*100 as DeathPercentage --, total_deaths, (total_deaths/total_cases) * 100 AS DeathPercentage
FROM PortfolioProject..CovidDeaths
-- WHERE location LIKE '%states%'
WHERE continent IS NOT NULL
--GROUP BY date
ORDER BY 1, 2;
---- Over 2% death percentage over the world

--- Looking at Total Population vs Vaccination (total ppl got vaccinated)

SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
    SUM(CONVERT(int, vac.new_vaccinations)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
-- (RollingPeopleVaccinated/population)*100
FROM PortfolioProject..CovidDeaths dea
JOIN PortfolioProject..CovidVaccinations vac
    ON dea.location = vac.LOCATION
    AND dea.date = vac.date
WHERE dea.continent IS NOT NULL
ORDER BY 2,3;


-- USE CTE
WITH PopvsVac (continent, location, date, population,new_vaccinations, RollingPeopleVaccinated)
AS 
 (
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
    SUM(CONVERT(int, vac.new_vaccinations)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
-- (RollingPeopleVaccinated/population)*100
FROM PortfolioProject..CovidDeaths dea
JOIN PortfolioProject..CovidVaccinations vac
    ON dea.location = vac.LOCATION
    AND dea.date = vac.date
WHERE dea.continent IS NOT NULL
---ORDER BY 2,3
)
SELECT *, (RollingPeopleVaccinated/Population)*100
FROM PopvsVac;


---TEMP TABLE
DROP TABLE if exists #PercentPopulationVaccinated
CREATE TABLE #PercentPopulationVaccinated
(
    Continent nvarchar(255),
    Location nvarchar(255),
    Date datetime,
    Population numeric,
    new_vaccinations numeric,
    RollingPeopleVaccinated numeric
)
INSERT INTO #PercentPopulationVaccinated
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
    SUM(CONVERT(int, vac.new_vaccinations)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
-- (RollingPeopleVaccinated/population)*100
FROM PortfolioProject..CovidDeaths dea
JOIN PortfolioProject..CovidVaccinations vac
    ON dea.location = vac.LOCATION
    AND dea.date = vac.date
--- WHERE dea.continent IS NOT NULL
--- ORDER BY 2,3

SELECT *, (RollingPeopleVaccinated/Population)*100
FROM #PercentPopulationVaccinated;


--- Creating view to store data for later visualisation
CREATE VIEW PercentPopulationVaccinated AS
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations,
    SUM(CONVERT(int, vac.new_vaccinations)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
-- (RollingPeopleVaccinated/population)*100
FROM PortfolioProject..CovidDeaths dea
JOIN PortfolioProject..CovidVaccinations vac
    ON dea.location = vac.location
    AND dea.date = vac.date
WHERE dea.continent IS NOT NULL;
--- ORDER BY 2,3


SELECT * 
FROM PercentPopulationVaccinated;



