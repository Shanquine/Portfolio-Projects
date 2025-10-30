SELECT *
FROM [Portfolio Projects]..CovidDeaths
where continent is not null
order by 3,4

--SELECT *
--FROM [Portfolio Projects]..CovidVaccinations
--order by 3,4

-- Select Data that we are going to be using

select location, date, total_cases, new_cases, total_deaths, population
FROM [Portfolio Projects]..CovidDeaths
where continent is not null
order by 1,2

-- looking at Total cases vs Total deaths

select location, date, total_cases, total_deaths,(total_deaths/total_cases)*100 as Deathpercentage
FROM [Portfolio Projects]..CovidDeaths
where location like '%states%'
and continent is not null
order by 1,2

--looking at total cases vs population

select location, date, population,total_cases, (total_cases/population)*100 as casespercentage
FROM [Portfolio Projects]..CovidDeaths
--where location like '%states%'
order by 1,2

--looking at the countries with the highest infection rate compared to population

select location, population, MAX(total_cases) as highestinfectioncount, MAX((total_cases/population))*100 as Populationinfectedpercentage
FROM [Portfolio Projects]..CovidDeaths
--where location like '%states%'
where continent is not null
group by location, population
order by Populationinfectedpercentage DESC

--Showing countries with highest Death count per population

select location, MAX(cast(Total_deaths as int)) as TotalDeathCount
from [Portfolio Projects]..CovidDeaths
--where location like '%states%'
where continent is not null
group by location
order by TotalDeathCount DESC

--LET'S BREAK THINGS OUT AS CONTINENT

--Showing the continents with the highest death count

select continent, MAX(cast(Total_deaths as int)) as TotalDeathCount
from [Portfolio Projects]..CovidDeaths
--where location like '%states%'
where continent is not null
group by continent
order by TotalDeathCount DESC


-- GLOBAL NUMBERS
select SUM(new_cases) as total_cases, SUM(cast (new_deaths as int)) as total_deaths,SUM(cast (new_deaths as int))/SUM(new_cases)*100 as DeathPercentage
FROM [Portfolio Projects]..CovidDeaths
--where location like '%states%'
where continent is not null
--group by date
order by 1,2

--looking at total population vs vaccination

select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
,SUM(cast(vac.new_vaccinations as int)) OVER(Partition by dea.location Order by dea.location, 
dea.date) as RollingPeopleVaccinated
from [Portfolio Projects]..CovidDeaths dea
Join [Portfolio Projects]..CovidVaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
order by 2,3

--USE CTE

with PopVsVac (Continent, Location, Date, Population, New_vaccinations, RollingPeopleVaccinated)
as
(
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
,SUM(cast(vac.new_vaccinations as int)) OVER(Partition by dea.location Order by dea.location, 
dea.date) as RollingPeopleVaccinated
from [Portfolio Projects]..CovidDeaths dea
Join [Portfolio Projects]..CovidVaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--order by 2,3
)
select *, (RollingPeopleVaccinated/Population)*100
from PopVsVac

--TEMP TABLE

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
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
,SUM(cast(vac.new_vaccinations as int)) OVER(Partition by dea.location Order by dea.location, 
dea.date) as RollingPeopleVaccinated
from [Portfolio Projects]..CovidDeaths dea
Join [Portfolio Projects]..CovidVaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date
--where dea.continent is not null
--order by 2,3
select *, (RollingPeopleVaccinated/Population)*100
from 


--Creating View to store data for later visusalization

Create View PercentPopulationVaccinated as
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
,SUM(cast(vac.new_vaccinations as int)) OVER(Partition by dea.location Order by dea.location, 
dea.date) as RollingPeopleVaccinated
from [Portfolio Projects]..CovidDeaths dea
Join [Portfolio Projects]..CovidVaccinations vac
	On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--order by 2,3

select *
from PercentPopulationVaccinated