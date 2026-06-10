USE portfolio;
GO

DROP TABLE IF EXISTS dbo.CovidDeaths;
GO

CREATE TABLE dbo.CovidDeaths (
    iso_code NVARCHAR(50),
    continent NVARCHAR(100),
    location NVARCHAR(255),
    date NVARCHAR(50),
    population FLOAT,
    total_cases FLOAT,
    new_cases FLOAT,
    new_cases_smoothed FLOAT,
    total_deaths FLOAT,
    new_deaths FLOAT,
    new_deaths_smoothed FLOAT,
    total_cases_per_million FLOAT,
    new_cases_per_million FLOAT,
    new_cases_smoothed_per_million FLOAT,
    total_deaths_per_million FLOAT,
    new_deaths_per_million FLOAT,
    new_deaths_smoothed_per_million FLOAT,
    reproduction_rate FLOAT,
    icu_patients FLOAT,
    icu_patients_per_million FLOAT,
    hosp_patients FLOAT,
    hosp_patients_per_million FLOAT,
    weekly_icu_admissions FLOAT,
    weekly_icu_admissions_per_million FLOAT,
    weekly_hosp_admissions FLOAT,
    weekly_hosp_admissions_per_million FLOAT
);
BULK INSERT dbo.CovidDeaths
FROM "C:\Users\Admin\Downloads\CovidDeaths.csv"
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    TABLOCK
);


USE portfolio;
GO

DROP TABLE IF EXISTS dbo.CovidVaccinations;
GO

CREATE TABLE dbo.CovidVaccinations (
    iso_code NVARCHAR(50),
    continent NVARCHAR(100),
    location NVARCHAR(255),
    date NVARCHAR(50),
    new_tests FLOAT,
    total_tests FLOAT,
    total_tests_per_thousand FLOAT,
    new_tests_per_thousand FLOAT,
    new_tests_smoothed FLOAT,
    new_tests_smoothed_per_thousand FLOAT,
    positive_rate FLOAT,
    tests_per_case FLOAT,
    tests_units NVARCHAR(100),
    total_vaccinations FLOAT,
    people_vaccinated FLOAT,
    people_fully_vaccinated FLOAT,
    new_vaccinations FLOAT,
    new_vaccinations_smoothed FLOAT,
    total_vaccinations_per_hundred FLOAT,
    people_vaccinated_per_hundred FLOAT,
    people_fully_vaccinated_per_hundred FLOAT,
    new_vaccinations_smoothed_per_million FLOAT,
    stringency_index FLOAT,
    population_density FLOAT,
    median_age FLOAT,
    aged_65_older FLOAT,
    aged_70_older FLOAT,
    gdp_per_capita FLOAT,
    extreme_poverty FLOAT,
    cardiovasc_death_rate FLOAT,
    diabetes_prevalence FLOAT,
    female_smokers FLOAT,
    male_smokers FLOAT,
    handwashing_facilities FLOAT,
    hospital_beds_per_thousand FLOAT,
    life_expectancy FLOAT,
    human_development_index FLOAT
);

BULK INSERT dbo.CovidVaccinations
FROM "C:\Users\Admin\Downloads\CovidVaccinations.csv"
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    TABLOCK
);

--SELECT *
--FROM portfolio.dbo.CovidDeaths
--order  by 3,4;

--SELECT *
--FROM portfolio.dbo.CovidVaccinations
--order by 3,4;

--select data that is being used 

SELECT location,date,total_cases,new_cases,total_deaths,population
FROM portfolio.dbo.CovidDeaths
order by 1;

-- total cases vs total deaths 
SELECT location, TRY_CONVERT(DATE, [date], 105) AS covid_date
,total_cases,total_deaths,(total_deaths/total_cases)*100 as death_percent
FROM portfolio.dbo.CovidDeaths
where location like '%india%'
order by covid_date desc;


--- total cases vs population 
SELECT location, TRY_CONVERT(DATE, [date], 105) AS covid_date,population
,total_cases,(total_cases/population)*100 as case_percent,total_deaths
FROM portfolio.dbo.CovidDeaths
where location like '%kingdom%'
order by case_percent desc ;

-- countries with highest infection rate 
SELECT location,population,max(total_cases) as highestinfection, MAX((total_cases/population)*100) as percentpopinfected
FROM portfolio.dbo.CovidDeaths
group by location,population 
order by percentpopinfected desc;

-- countries with highest death count by population 
SELECT location,max(total_deaths) as highestdeaths 
FROM portfolio.dbo.CovidDeaths
where continent is not null
group by location
order by highestdeaths desc ;

-- break things by continent 
SELECT continent,max(total_deaths) as highestdeaths 
FROM portfolio.dbo.CovidDeaths
where continent is not null
group by continent
order by highestdeaths desc ;

SELECT location,max(total_deaths) as highestdeaths 
FROM portfolio.dbo.CovidDeaths
where continent is  null
group by location
order by highestdeaths desc ;

-- global numbers 
SELECT
--TRY_CONVERT(DATE, [date], 105) AS covid_date,
sum(new_cases) as total_cases,SUM(new_deaths) as Totaldeaths,
(SUM(new_deaths)/SUM(new_cases)*100) as deathpercenatge
FROM portfolio.dbo.CovidDeaths
where continent is not null
--group by  TRY_CONVERT(DATE, [date], 105) 
order by 1,2 ;

--- vaccinations

--- total population  vs vaccinations 
select  dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
sum(vac.new_vaccinations) over (partition by dea.location order by dea.location) as rollingpplvaccinated
from  portfolio.dbo.CovidDeaths as dea
join  portfolio.dbo.CovidVaccinations as vac
on dea.location = vac.location
and dea.date = vac.date
where dea.continent is not null
order by 2,3 ;

-- with cte--

with popvsvac (continent,location,date,population,new_vaccinations,rollingpplvaccinated)
as
(
select  dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
sum(vac.new_vaccinations) over (partition by dea.location order by dea.location) as rollingpplvaccinated
from  portfolio.dbo.CovidDeaths as dea
join  portfolio.dbo.CovidVaccinations as vac
on dea.location = vac.location
and dea.date = vac.date
where dea.continent is not null
)
select * ,(rollingpplvaccinated/population)*100 as vaccpopulation
from popvsvac;
-- temp table 

DROP TABLE IF EXISTS #percentpplvaccinated;

create table #percentpplvaccinated
(
Continent nvarchar(255),
location nvarchar(255),
date NVARCHAR(50),
population numeric,
New_vaccination numeric,
rollingpplvaccinated numeric
);
insert into #percentpplvaccinated

--with popvsvac (continent,location,date,population,new_vaccinations,rollingpplvaccinated)
--as

select  dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
sum(vac.new_vaccinations) over (partition by dea.location order by dea.location) as rollingpplvaccinated
from  portfolio.dbo.CovidDeaths as dea
join  portfolio.dbo.CovidVaccinations as vac
on dea.location = vac.location
and dea.date = vac.date
where dea.continent is not null



select * ,(rollingpplvaccinated/population)*100 as vaccpopulation
from #percentpplvaccinated;

-- creating view to store data for later visualising --
USE portfolio;

go
create view percentpopulatedvaccinations  as 
select  dea.continent,dea.location,dea.date,dea.population,vac.new_vaccinations,
sum(vac.new_vaccinations) over (partition by dea.location order by dea.location) as rollingpplvaccinated
from  portfolio.dbo.CovidDeaths as dea
join  portfolio.dbo.CovidVaccinations as vac
on dea.location = vac.location
and dea.date = vac.date
where dea.continent is not null



SELECT *
FROM percentpopulatedvaccinations;