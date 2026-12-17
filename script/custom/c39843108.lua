--Beyond the Darkness Itself
local s,id=GetID()
local ID_MANOR=39843127
local ID_DARK_EMPEROR=39843118
function s.initial_effect(c)
	--You can only control 1 face-up "Beyond the Darkness Itself"
	c:SetUniqueOnField(1,0,id)
	--Activate
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	--During either turn: You can banish 1 "Lord of Darkness" monster from your GY
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_SZONE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END+TIMING_END_PHASE)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.gyrmtg)
	e2:SetOperation(s.gyrmop)
	c:RegisterEffect(e2)
	--If "Lord of Darkness - Dark Emperor" and "Lord's Dark Manor" are on the field, monsters sent to the GY are banished instead
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetProperty(EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_IGNORE_RANGE+EFFECT_FLAG_IGNORE_IMMUNE)
	e3:SetCode(EFFECT_TO_GRAVE_REDIRECT)
	e3:SetRange(LOCATION_SZONE)
	e3:SetTargetRange(0xff,0xff)
	e3:SetValue(LOCATION_REMOVED)
	e3:SetCondition(s.rmcon)
	e3:SetTarget(s.rmtarget)
	c:RegisterEffect(e3)
end
s.listed_series={0xe0d}
s.listed_names={ID_MANOR,ID_DARK_EMPEROR}
function s.gyfilter(c)
	return c:IsSetCard(0xe0d) and c:IsMonster() and c:IsAbleToRemove()
end
function s.gyrmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.gyfilter,tp,LOCATION_GRAVE,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_GRAVE)
end
function s.gyrmop(e,tp,eg,ep,ev,re,r,rp)
	if not e:GetHandler():IsRelateToEffect(e) then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.gyfilter),tp,LOCATION_GRAVE,0,1,1,nil)
	if #g>0 then
		Duel.HintSelection(g,true)
		Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
	end
end
function s.manorfilter(c)
	return c:IsFaceup() and c:IsCode(ID_MANOR)
end
function s.empfilter(c)
	return c:IsFaceup() and c:IsCode(ID_DARK_EMPEROR)
end
function s.rmcon(e)
	return Duel.IsExistingMatchingCard(s.manorfilter,0,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
		and Duel.IsExistingMatchingCard(s.empfilter,0,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
end
function s.rmtarget(e,c)
	return not c:IsLocation(LOCATION_OVERLAY) and (c:IsMonster() or not c:IsSpellTrap())
end