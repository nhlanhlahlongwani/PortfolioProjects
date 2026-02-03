select  * 
from [CovidVaccination]
ORDER BY 3,4;

--select  * 
--from [CovidDeaths]
--ORDER BY 3,4

SELECT location, date, total_cases, new_cases, total_deaths,population
FROM [PortfolioProject].[dbo].[CovidDeaths]
ORDER BY 1,2

-- total cases vs total deaths 

SELECT location, date,total_cases, total_deaths, (total_deaths/total_cases) *100 as DeathPercentage
FROM [PortfolioProject].[dbo].[CovidDeaths]
WHERE location like '%states%'
ORDER BY 1,2

--- total cases vs population
SELECT location, date,total_cases, population, (total_cases/population) *100 as PercentPopulationInfected
FROM [PortfolioProject].[dbo].[CovidDeaths]
WHERE location like '%states%'
ORDER BY 1,2

-- countries with highest infection rate

SELECT location, population, Max(total_cases) as HighestCount, MAX((total_cases/population)) *100 as PopulationInfected
FROM [PortfolioProject].[dbo].[CovidDeaths]
--WHERE location like '%states%'
Group by location,population
ORDER BY PopulationInfected desc

-- Countries with high death count


SELECT location,MAX(cast(total_deaths as int)) as TotalDeaths
FROM [PortfolioProject].[dbo].[CovidDeaths]
WHERE continent is null
Group by location
ORDER BY TotalDeaths desc

--Global Numbers 
SELECT SUM(new_cases) as total_cases, SUM(cast(new_deaths as int)) as total_deaths,
SUM(cast(new_deaths as int))/SUM(new_cases)*100 as DeathPercentage
FROM [PortfolioProject].[dbo].[CovidDeaths]
WHERE continent is not null
ORDER BY 1,2

-- joinin the 2 tables
select * 
FROM [PortfolioProject].[dbo].[CovidDeaths]  dea
join
 [PortfolioProject].[dbo].[CovidVaccination]  vac
 on dea.location = vac.location
 and dea.date = vac.date

 -- looking at total population vs vaccinations

 SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
 ,SUM(cast(new_vaccinations as int)) OVER (partition by dea.location ORDER by dea.location,dea.date)
 as RollingPeopleVaccinated--,(RollingPeopleVaccinated/population)*100
FROM [PortfolioProject].[dbo].[CovidDeaths]  dea
join [PortfolioProject].[dbo].[CovidVaccination]  vac
 on dea.location = vac.location
 and dea.date = vac.date
 WHERE dea.continent is not null
 ORDER BY 2,3

 -- use cte
 WITH PopvsVac (continent, location, date, population, new_vaccinations, rollingpeoplevaccinated)
 AS (
  SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
 ,SUM(cast(new_vaccinations as int)) OVER (partition by dea.location ORDER by dea.location,dea.date)
 as RollingPeopleVaccinated--,(RollingPeopleVaccinated/population)*100
FROM [PortfolioProject].[dbo].[CovidDeaths]  dea
join [PortfolioProject].[dbo].[CovidVaccination]  vac
 on dea.location = vac.location
 and dea.date = vac.date
 WHERE dea.continent is not null
 --and   dea.location like '%Albania%'
 --ORDER BY 2,3
 )
 Select *, (RollingPeopleVaccinated/population)*100
 from PopvsVac

 -- TEMP TABLE
 drop table if exists #percentpopulatedVaccinated
 create table #percentpopulatedVaccinated
 (
 Continet nvarchar(255),
 location nvarchar(255),
 Date datetime,
 population numeric,
 New_vaccinations numeric,
 RollingPeopleVaccinated numeric)

 Insert into #percentpopulatedVaccinated
 SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
 ,SUM(cast(new_vaccinations as int)) OVER (partition by dea.location ORDER by dea.location,dea.date)
 as RollingPeopleVaccinated--,(RollingPeopleVaccinated/population)*100
FROM [PortfolioProject].[dbo].[CovidDeaths]  dea
join [PortfolioProject].[dbo].[CovidVaccination]  vac
 on dea.location = vac.location
 and dea.date = vac.date
 WHERE dea.continent is not null
 --and   dea.location like '%Albania%'
 --ORDER BY 2,3

 select * from  #percentpopulatedVaccinated

 -- creating a view to store dta for later visualizations

 Create view percentpopulatedVaccinated as

 SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
 ,SUM(cast(new_vaccinations as int)) OVER (partition by dea.location ORDER by dea.location,dea.date)
 as RollingPeopleVaccinated--,(RollingPeopleVaccinated/population)*100
FROM [PortfolioProject].[dbo].[CovidDeaths]  dea
join [PortfolioProject].[dbo].[CovidVaccination]  vac
 on dea.location = vac.location
 and dea.date = vac.date
 WHERE dea.continent is not null

 select * from percentpopulatedVaccinated