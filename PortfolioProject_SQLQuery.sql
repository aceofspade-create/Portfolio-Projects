/*
COVID 19 DATA EXPLORATION

Skills used: Joins, CTE's, Temp Tables, Windows Functions, Aggregate Functions, Creating Views, Converting Data Types

*/

--Print all data from CovidDeaths schemer 

SELECT *
FROM PortfolioProject..CovidDeaths$
WHERE continent is not null 
ORDER BY 3,4



-- Select data to begin with

SELECT Location, date, total_cases, new_cases,total_deaths, population
FROM PortfolioProject..CovidDeaths$
WHERE continent is not null 
ORDER BY 1,2


-- Total Cases vs Total Deaths
-- Shows likelihood of dying if you contract covid in Zambia

SELECT Location, date, total_cases,total_deaths,(total_deaths/total_cases) * 100 as DeathPercentage
FROM PortfolioProject..CovidDeaths$
WHERE Location = 'Zambia'
AND continent is not null
ORDER BY 1,2


-- Total Cases vs Population
-- Shows what percentage of population infected with Covid

SELECT Location, date, total_cases,population,(total_cases/population) * 100 as PercentPopulationInfected
FROM PortfolioProject..CovidDeaths$
--WHERE Location = 'Zambia'
ORDER BY 1,2


-- Countries with Highest Infection Rate compared to Population

SELECT Location, Population, MAX(total_cases) as HighestInfectionCount,  Max((total_cases/population))*100 as PercentPopulationInfected
FROM PortfolioProject..CovidDeaths$
GROUP BY Location, Population
ORDER BY PercentPopulationInfected desc



-- Countries with Highest Death Count per Population

SELECT Location, MAX(CONVERT(INT,total_deaths)) as  TotalDeathCount
FROM PortfolioProject..CovidDeaths$
WHERE continent is not null 
GROUP BY Location
ORDER BY TotalDeathCount



-- BREAKING THINGS DOWN BY CONTINENT

-- Showing contintents with the highest death count per population

SELECT Continent, MAX(CONVERT(INT,total_deaths)) as  TotalDeathCount
FROM PortfolioProject..CovidDeaths$
WHERE continent is not null 
GROUP BY Continent
ORDER BY TotalDeathCount desc



-- GLOBAL NUMBERS

SELECT  SUM(new_cases) as TotalCases, SUM(CAST(new_deaths AS INT)) AS TotalDeaths, SUM(CAST(new_deaths AS INT))/SUM(new_cases) * 1000 as DeathPercentage
FROM PortfolioProject..CovidDeaths$
WHERE continent is not null 
ORDER BY 1,2


-- Total Population vs Vaccinations
-- Shows Percentage of Population that has recieved at least one Covid Vaccine

SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.Location Order by dea.location, dea.Date) as RollingPeopleVaccinated
--, (RollingPeopleVaccinated/population)*100
FROM PortfolioProject..CovidDeaths$ dea
JOIN PortfolioProject..CovidVaccinations$ vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent is not null 
ORDER BY 2,3



-- Using CTE to perform Calculation on Partition By in previous query

With PopvsVac (Continent, Location, Date, Population, New_Vaccinations, RollingPeopleVaccinated)
as
(
 SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.Location Order by dea.location, dea.Date) as RollingPeopleVaccinated
--, (RollingPeopleVaccinated/population)*100
FROM PortfolioProject..CovidDeaths$ dea
JOIN PortfolioProject..CovidVaccinations$ vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent is not null 
--ORDER BY 2,3
)
Select *, (RollingPeopleVaccinated/Population)*100
From PopvsVac




-- Using Temp Table to perform Calculation on Partition By in previous query

DROP Table if exists #PercentPopulationVaccinated
Create Table #PercentPopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric,
New_vaccinations numeric,
RollingPeopleVaccinated numeric
)

Insert into #PercentPopulationVaccinated
 SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.Location Order by dea.location, dea.Date) as RollingPeopleVaccinated
--, (RollingPeopleVaccinated/population)*100
FROM PortfolioProject..CovidDeaths$ dea
JOIN PortfolioProject..CovidVaccinations$ vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent is not null 

Select *, (RollingPeopleVaccinated/Population)*100
From #PercentPopulationVaccinated



-- Creating View to store data for later visualizations
-- PercentPopulationVaccinated View

Create View PercentPopulationVaccinated as
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, SUM(CAST(vac.new_vaccinations AS INT)) OVER (Partition by dea.Location Order by dea.location, dea.Date) as RollingPeopleVaccinated
--, (RollingPeopleVaccinated/population)*100
FROM PortfolioProject..CovidDeaths$ dea
JOIN PortfolioProject..CovidVaccinations$ vac
	ON dea.location = vac.location
	AND dea.date = vac.date
WHERE dea.continent is not null 



-- TotalDeathCount View

CREATE VIEW TotalDeathCount AS
SELECT Location, MAX(CONVERT(INT,total_deaths)) as  TotalDeathCount
FROM PortfolioProject..CovidDeaths$
WHERE continent is not null 
GROUP BY Location
--ORDER BY TotalDeathCount
SELECT *
FROM TotalDeathCount



--CountryTotalDeathCount   View

CREATE VIEW CountryTotalDeathCount AS
SELECT Location, MAX(CONVERT(INT,total_deaths)) as  TotalDeathCount
FROM PortfolioProject..CovidDeaths$
WHERE continent is not null 
GROUP BY Location
--ORDER BY TotalDeathCount


-- PercentPopulationInfected View

CREATE VIEW PercentPopulationInfected AS
SELECT Location, Population, MAX(total_cases) as HighestInfectionCount,  Max((total_cases/population))*100 as PercentPopulationInfected
FROM PortfolioProject..CovidDeaths$
GROUP BY Location, Population
--ORDER BY PercentPopulationInfected desc



--LikelyHoodZambia View

CREATE VIEW LikelyHoodZambia AS
SELECT Location, date, total_cases,total_deaths,(total_deaths/total_cases) * 100 as DeathPercentage
FROM PortfolioProject..CovidDeaths$
WHERE Location = 'Zambia'
AND continent is not null
--ORDER BY 1,2