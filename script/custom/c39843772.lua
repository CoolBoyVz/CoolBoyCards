--Aromaseraphy Bergamot
local s,id=GetID()
local AROMA_SET=SET_AROMA or 0xc9

function s.initial_effect(c)
	c:EnableReviveLimit()
	--Synchro Summon: 1 "Aroma" Tuner + 1+ non-Tuner monsters
	if Synchro and Synchro.AddProcedure then
		Synchro.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsSetCard,AROMA_SET),1,1,Synchro.NonTuner(nil),1,99)
	else
		aux.AddSynchroProcedure(c,aux.FilterBoolFunctionEx(Card.IsSetCard,AROMA_SET),aux.NonTuner(nil),1)
	end
	--Effect 1: While your LP > opponent's and you control another Plant monster, opponent cannot activate Normal Spell/Trap Cards
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(0,1)
	e1:SetCondition(s.actcon)
	e1:SetValue(s.aclimit)
	c:RegisterEffect(e1)
	--Effect 2: If LP difference is 4000 or less, all monsters opponent controls lose ATK equal to half the difference
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(0,LOCATION_MZONE)
	e2:SetCondition(s.atkcon)
	e2:SetValue(s.atkval)
	c:RegisterEffect(e2)
	--Effect 3: If you gain LP: Each player banishes top 3 cards of Deck; if you banished an "Aroma" monster, you can SS 1 monster banished this way during End Phase
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e3:SetCategory(CATEGORY_REMOVE|CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_RECOVER)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id)
	e3:SetCondition(s.rmcon)
	e3:SetTarget(s.rmtg)
	e3:SetOperation(s.rmop)
	c:RegisterEffect(e3)
end
s.listed_series={AROMA_SET}

--Effect 1: LP > opponent's & another face-up Plant monster
function s.plantfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_PLANT)
end
function s.actcon(e)
	local tp=e:GetHandlerPlayer()
	return Duel.GetLP(tp)>Duel.GetLP(1-tp)
		and Duel.IsExistingMatchingCard(s.plantfilter,tp,LOCATION_MZONE,0,1,e:GetHandler())
end
function s.aclimit(e,re,tp)
	local rc=re:GetHandler()
	return re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsActiveType(TYPE_SPELL|TYPE_TRAP)
		and not rc:IsType(TYPE_QUICKPLAY|TYPE_CONTINUOUS|TYPE_EQUIP|TYPE_FIELD|TYPE_RITUAL|TYPE_COUNTER)
end

--Effect 2: LP difference <= 4000 -> opponent's monsters lose half the difference in ATK
function s.atkcon(e)
	local tp=e:GetHandlerPlayer()
	return math.abs(Duel.GetLP(tp)-Duel.GetLP(1-tp))<=4000
end
function s.atkval(e,c)
	local tp=e:GetHandlerPlayer()
	local diff=math.abs(Duel.GetLP(tp)-Duel.GetLP(1-tp))
	return -math.floor(diff/2)
end

--Effect 3: LP-gain trigger
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	return ep==tp and ev>0
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,6,PLAYER_ALL,LOCATION_DECK)
end
function s.aroma_mon_filter(c)
	return c:IsSetCard(AROMA_SET) and c:IsType(TYPE_MONSTER) and c:IsLocation(LOCATION_REMOVED)
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	local g1=Duel.GetDecktopGroup(tp,3)
	local g2=Duel.GetDecktopGroup(1-tp,3)
	local rg=Group.CreateGroup()
	rg:Merge(g1)
	rg:Merge(g2)
	if #rg==0 then return end
	Duel.DisableShuffleCheck()
	Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)
	local og1=g1:Filter(Card.IsLocation,nil,LOCATION_REMOVED)
	local og_all=rg:Filter(Card.IsLocation,nil,LOCATION_REMOVED)
	if og1:IsExists(s.aroma_mon_filter,1,nil) and og_all:IsExists(Card.IsType,1,nil,TYPE_MONSTER) then
		local fid=e:GetHandler():GetFieldID()
		for tc in aux.Next(og_all) do
			if tc:IsType(TYPE_MONSTER) then
				tc:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1,fid)
			end
		end
		og_all:KeepAlive()
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
		e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
		e1:SetCode(EVENT_PHASE|PHASE_END)
		e1:SetCountLimit(1,{id,1})
		e1:SetLabel(fid)
		e1:SetLabelObject(og_all)
		e1:SetCondition(s.spcon)
		e1:SetTarget(s.sptg)
		e1:SetOperation(s.spop)
		e1:SetReset(RESET_PHASE|PHASE_END)
		Duel.RegisterEffect(e1,tp)
	end
end
function s.spfilter(c,e,tp,fid)
	return c:GetFlagEffectLabel(id)==fid and c:IsType(TYPE_MONSTER)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local g=e:GetLabelObject()
	if not g or not g:IsExists(s.spfilter,1,nil,e,tp,e:GetLabel()) then
		if g then g:DeleteGroup() end
		e:Reset()
		return false
	end
	return true
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_REMOVED)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local g=e:GetLabelObject()
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local sg=g:FilterSelect(tp,s.spfilter,1,1,nil,e,tp,e:GetLabel())
		if #sg>0 then
			Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
	if g then g:DeleteGroup() end
end