--Borreload Assault Arson Dragon
local s,id=GetID()
local ROKKET_SET=SET_ROKKET or 0x102
local BORREL_SET=SET_BORREL or 0x10f

function s.initial_effect(c)
	--You can Tribute Summon this card by Tributing 1 DARK Dragon monster that was Special Summoned from the Extra Deck
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SUMMON_PROC)
	e1:SetCondition(s.otcon)
	e1:SetTarget(s.ottg)
	e1:SetOperation(s.otop)
	e1:SetValue(SUMMON_TYPE_TRIBUTE)
	c:RegisterEffect(e1)
	--If Tribute Summoned: destroy 1 opponent's monster, or all if Tributed a "Rokket" or "Borrel" monster (opponent cannot respond)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetCondition(s.descon)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
	--Check if a "Rokket" or "Borrel" monster was Tributed for its Tribute Summon
	local e2chk=Effect.CreateEffect(c)
	e2chk:SetType(EFFECT_TYPE_SINGLE)
	e2chk:SetCode(EFFECT_MATERIAL_CHECK)
	e2chk:SetValue(s.valcheck)
	e2chk:SetLabelObject(e2)
	c:RegisterEffect(e2chk)
	--Once per turn, if an opponent's monster(s) is destroyed: target 1 "Rokket" monster in your GY with ATK <= 1 of those monsters; Special Summon it in Defense Position
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET|EFFECT_FLAG_DELAY|EFFECT_FLAG_DAMAGE_STEP)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end
s.listed_series={ROKKET_SET,BORREL_SET}

--Effect 1: 1-Tribute Summon using a DARK Dragon Special Summoned from the Extra Deck
function s.otfilter(c,tp)
	return c:IsAttribute(ATTRIBUTE_DARK) and c:IsRace(RACE_DRAGON)
		and c:IsSummonLocation(LOCATION_EXTRA)
		and (c:IsControler(tp) or c:IsFaceup())
end
function s.otcon(e,c,minc)
	if c==nil then return true end
	local tp=c:GetControler()
	local mg=Duel.GetTributeGroup(c):Filter(s.otfilter,nil,tp)
	return minc<=1 and #mg>0 and Duel.GetMZoneCount(tp,mg:GetFirst())>0
end
function s.ottg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	local mg=Duel.GetTributeGroup(c):Filter(s.otfilter,nil,tp)
	local sg=aux.SelectUnselectGroup(mg,e,tp,1,1,aux.ChkfMMZ(1),1,tp,HINTMSG_RELEASE,nil,nil,true)
	if #sg>0 then
		sg:KeepAlive()
		e:SetLabelObject(sg)
		return true
	end
	return false
end
function s.otop(e,tp,eg,ep,ev,re,r,rp,c)
	local sg=e:GetLabelObject()
	if not sg then return end
	c:SetMaterial(sg)
	Duel.Release(sg,REASON_SUMMON|REASON_MATERIAL)
	sg:DeleteGroup()
end

--Material check for "Rokket" or "Borrel" monster
function s.matfilter(c)
	return c:IsSetCard(ROKKET_SET) or c:IsSetCard(BORREL_SET)
end
function s.valcheck(e,c)
	local g=c:GetMaterial()
	if g and g:IsExists(s.matfilter,1,nil) then
		e:GetLabelObject():SetLabel(1)
	else
		e:GetLabelObject():SetLabel(0)
	end
end

--Effect 2: Tribute Summon destroy effect (spell speed 4 / cannot respond)
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_TRIBUTE)
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=Duel.GetMatchingGroup(nil,tp,0,LOCATION_MZONE,nil)
	if chk==0 then return #g>0 end
	if e:GetLabel()==1 then
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
	else
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	end
	Duel.SetChainLimit(s.chainlm)
end
function s.chainlm(e,rp,tp)
	return tp==rp
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(nil,tp,0,LOCATION_MZONE,nil)
	if #g==0 then return end
	if e:GetLabel()==1 then
		Duel.Destroy(g,REASON_EFFECT)
	else
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		local sg=g:Select(tp,1,1,nil)
		Duel.Destroy(sg,REASON_EFFECT)
	end
end

--Effect 3: Once per turn, if an opponent's monster(s) is destroyed: revive 1 "Rokket" with ATK <= max destroyed monster's ATK
function s.dfilter(c,tp)
	return c:IsPreviousControler(1-tp) and c:IsPreviousLocation(LOCATION_MZONE) and c:IsType(TYPE_MONSTER)
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.dfilter,1,nil,tp)
end
function s.spfilter(c,e,tp,max_atk)
	return c:IsSetCard(ROKKET_SET) and c:IsType(TYPE_MONSTER)
		and c:IsAttackBelow(max_atk)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local dg=eg:Filter(s.dfilter,nil,tp)
	local max_atk=0
	for tc in dg:Iter() do
		local atk=tc:GetPreviousAttackOnField()
		if atk>max_atk then max_atk=atk end
	end
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.spfilter(chkc,e,tp,max_atk) end
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and #dg>0
		and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp,max_atk) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp,max_atk)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
end